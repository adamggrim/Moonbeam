import Foundation
import SwiftUI
import Testing
@testable import Moonbeam

@Suite(.serialized) struct MoonbeamTelemetryTests {
    @Test("Broadcast delivers the same error to multiple concurrent consumers")
    func concurrentConsumersReceiveSameError() async {
        let expectedMessage = "broadcast-\(UUID().uuidString)"

        let firstConsumer = await makeConsumer(matching: expectedMessage)
        let secondConsumer = await makeConsumer(matching: expectedMessage)

        MoonbeamTelemetry.reportNonFatalError(expectedMessage)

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

        let firstStream = MoonbeamTelemetry.nonFatalErrors
        let secondStream = MoonbeamTelemetry.nonFatalErrors

        MoonbeamTelemetry.reportNonFatalError(first)
        MoonbeamTelemetry.reportNonFatalError(second)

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

        MoonbeamTelemetry.reportNonFatalError(expectedMessage)

        let activeResult = await activeConsumer.value
        #expect(activeResult == expectedMessage)
    }

    @Test("Subscribers only receive errors reported after subscription")
    func lateSubscriberDoesNotReceivePastErrors() async {
        let token = UUID().uuidString
        let pastMessage = "past-\(token)"
        let futureMessage = "future-\(token)"

        MoonbeamTelemetry.reportNonFatalError(pastMessage)

        let stream = MoonbeamTelemetry.nonFatalErrors
        MoonbeamTelemetry.reportNonFatalError(futureMessage)

        let received = await collect(count: 1, containing: token, from: stream)
        #expect(received == [futureMessage])
    }

    @Test("Buffer retains only the newest non-fatal errors when overflowing")
    func bufferingNewestDropsOldestOnOverflow() async {
        let limit = MoonbeamTelemetry.nonFatalErrorBufferLimit
        let total = limit + 10
        let token = UUID().uuidString
        let endSentinel = "end-\(token)"

        let stream = MoonbeamTelemetry.nonFatalErrors
        for index in 0..<total {
            MoonbeamTelemetry.reportNonFatalError("\(token)-\(index)")
        }
        MoonbeamTelemetry.reportNonFatalError(endSentinel)

        var received: [String] = []
        var seenBeforeSentinel = 0
        for await message in stream {
            if message == endSentinel { break }
            seenBeforeSentinel += 1
            if message.hasPrefix("\(token)-") {
                received.append(message)
            }
        }

        let expectedTail = ((total - received.count)..<total).map { "\(token)-\($0)" }
        #expect(seenBeforeSentinel <= limit - 1)
        #expect(received.count >= limit - 5)
        #expect(received == expectedTail)
    }

    @Test("Invalid provider configurations emit non-fatal telemetry errors")
    func invalidConfigurationsEmitTelemetry() async {
        let emptyGradient = await captureTelemetry(containing: "Falling back to a clear track") {
            _ = ColorGradient(colors: [])
        }
        #expect(emptyGradient.contains("ColorGradient"))

        let singleGradient = await captureTelemetry(containing: "Duplicating the single color") {
            _ = ColorGradient(colors: [.red])
        }
        #expect(singleGradient.contains("ColorGradient"))

        let invalidHardEdge = await captureTelemetry(containing: "hardEdge(steps:)") {
            _ = ColorGradient(colors: [.black, .white]).hardEdge(steps: 1)
        }
        #expect(invalidHardEdge.contains("received 1"))

        let overlappingBends = await captureTelemetry(containing: "overlapping bend sections") {
            _ = ColorSpectrum.hsb(
                saturationBends: [
                    .oneWay(startHue: 0.0, endHue: 0.5, target: 0.5),
                    .oneWay(startHue: 0.4, endHue: 0.8, target: 0.8)
                ]
            )
        }
        #expect(overlappingBends.contains("HSB Saturation"))

        let overflowingMonochrome = await captureTelemetry(containing: "exceeds 1.0") {
            _ = ColorSpectrum.hsb(
                startSections: [.black(fraction: 0.6)],
                endSections: [.white(fraction: 0.6)]
            )
        }
        #expect(overflowingMonochrome.contains("HSB Monochrome"))

        for message in [emptyGradient, singleGradient, invalidHardEdge, overlappingBends, overflowingMonochrome] {
            #expect(!message.hasPrefix("Moonbeam:"))
        }
    }

    private func captureTelemetry(
        containing expectedSubstring: String,
        during action: () -> Void
    ) async -> String {
        let stream = MoonbeamTelemetry.nonFatalErrors
        action()
        return await collect(count: 1, containing: expectedSubstring, from: stream).first ?? ""
    }

    private func makeConsumer(
        matching expectedMessage: String
    ) async -> Task<String?, Never> {
        let (readyStream, readyContinuation) = AsyncStream.makeStream(of: Void.self)
        let task = Task<String?, Never> {
            let stream = MoonbeamTelemetry.nonFatalErrors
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
