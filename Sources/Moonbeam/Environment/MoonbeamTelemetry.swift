import Foundation
import os

/// A lightweight wrapper for telemetry and non-fatal production logging.
public enum MoonbeamTelemetry {
    internal static let nonFatalErrorBufferLimit: Int = 64

    private static let loggerStorage = OSAllocatedUnfairLock(
        initialState: Logger(subsystem: "com.moonbeam", category: "Configuration")
    )

    private static let continuationsStorage = OSAllocatedUnfairLock(
        initialState: [UUID: AsyncStream<String>.Continuation]()
    )

    /// The logger used for internal package telemetry.
    public static var logger: Logger {
        get { loggerStorage.withLock { $0 } }
        set { loggerStorage.withLock { $0 = newValue } }
    }

    /// A stream that broadcasts non-fatal errors to each consuming task.
    public static var nonFatalErrors: AsyncStream<String> {
        let id = UUID()
        return AsyncStream(bufferingPolicy: .bufferingNewest(nonFatalErrorBufferLimit)) { continuation in
            continuationsStorage.withLock { $0[id] = continuation }
            continuation.onTermination = { _ in
                continuationsStorage.withLock { _ = $0.removeValue(forKey: id) }
            }
        }
    }

    internal static func reportNonFatalError(_ message: String) {
        logger.error("Moonbeam configuration error: \(message, privacy: .public)")
        let activeContinuations = continuationsStorage.withLock { Array($0.values) }
        for continuation in activeContinuations {
            continuation.yield(message)
        }
    }
}
