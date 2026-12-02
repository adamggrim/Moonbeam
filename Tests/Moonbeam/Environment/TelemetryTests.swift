import Foundation
import Testing
@testable import Moonbeam

@Suite(.serialized) struct TelemetryTests {
    @Test("Broadcast delivers the same error to multiple concurrent consumers")
    func concurrentConsumersReceiveSameError() async {
        let expectedMessage = "broadcast-\(UUID().uuidString)"

        let firstConsumer = await makeConsumer(matching: expectedMessage)
        let secondConsumer = await makeConsumer(matching: expectedMessage)

        Telemetry.reportNonFatalError(expectedMessage)

        let firstReceived = await firstConsumer.value
        let secondReceived = await secondConsumer.value

        #expect(firstReceived == expectedMessage)
        #expect(secondReceived == expectedMessage)
    }

    @Test("Broadcast delivers multiple errors in order to every consumer")
    func broadcastPreservesOrder() async {
        let token = UUID().uuidString
        let first = "first-\(token)"
        let second = "second-\(token)"

        let firstStream = Telemetry.nonFatalErrors
        let secondStream = Telemetry.nonFatalErrors

        Telemetry.reportNonFatalError(first)
        Telemetry.reportNonFatalError(second)

        let firstReceived = await collect(count: 2, containing: token, from: firstStream)
        let secondReceived = await collect(count: 2, containing: token, from: secondStream)

        #expect(firstReceived == [first, second])
        #expect(secondReceived == [first, second])
    }

    @Test("Cancelling one consumer removes it without disrupting other consumers")
    func cancelledConsumerDoesNotAffectOtherConsumers() async {
        let expectedMessage = "active-\(UUID().uuidString)"
        let unusedMessage = "cancelled-\(UUID().uuidString)"

        let cancelledConsumer = await makeConsumer(matching: unusedMessage)
        let activeConsumer = await makeConsumer(matching: expectedMessage)

        cancelledConsumer.cancel()
        let cancelledResult = await cancelledConsumer.value
        #expect(cancelledResult == nil)

        Telemetry.reportNonFatalError(expectedMessage)

        let activeResult = await activeConsumer.value
        #expect(activeResult == expectedMessage)
    }

    @Test("Subscribers only receive errors reported after subscription")
    func lateSubscriberDoesNotReceivePastErrors() async {
        let token = UUID().uuidString
        let pastMessage = "past-\(token)"
        let futureMessage = "future-\(token)"

        Telemetry.reportNonFatalError(pastMessage)

        let stream = Telemetry.nonFatalErrors
        Telemetry.reportNonFatalError(futureMessage)

        let received = await collect(count: 1, containing: token, from: stream)
        #expect(received == [futureMessage])
    }

    private func makeConsumer(
        matching expectedMessage: String
    ) async -> Task<String?, Never> {
        let (readyStream, readyContinuation) = AsyncStream.makeStream(of: Void.self)
        let task = Task<String?, Never> {
            let stream = Telemetry.nonFatalErrors
            readyContinuation.yield()
            readyContinuation.finish()

            for await message in stream {
                if message == expectedMessage {
                    return message
                }
            }
            return nil
        }

        var readyIterator = readyStream.makeAsyncIterator()
        _ = await readyIterator.next()
        return task
    }

    private func collect(
        count: Int,
        containing token: String,
        from stream: sending AsyncStream<String>
    ) async -> [String] {
        var collected: [String] = []
        collected.reserveCapacity(count)

        for await message in stream {
            if message.contains(token) {
                collected.append(message)
                if collected.count == count {
                    break
                }
            }
        }
        return collected
    }
}
