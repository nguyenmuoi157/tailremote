import Foundation
import ServiceManagement

/// Reference-backed lock; the protected value is only accessed while the lock is held.
final class CompatibilityLock<State>: @unchecked Sendable {
    private let lock = NSLock()
    private var state: State
    init(initialState: State) { state = initialState }
    func withLock<Result>(_ body: (inout State) throws -> Result) rethrows -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try body(&state)
    }
}

/// Use the original Swift concurrency nanosecond sleep API on Monterey.
struct CompatibilityDelay: Equatable, Sendable {
    let nanoseconds: UInt64
    static func seconds(_ value: Double) -> Self {
        Self(nanoseconds: UInt64(max(0, value) * 1_000_000_000))
    }
    static func milliseconds<T: BinaryInteger>(_ value: T) -> Self {
        seconds(Double(value) / 1_000)
    }
    static func sleep(for value: Self) async throws {
        try await Task<Never, Never>.sleep(nanoseconds: value.nanoseconds)
    }
}

@MainActor
enum LoginCompatibility {
    static var isEnabled: Bool {
        guard #available(macOS 13.0, *) else { return false }
        return SMAppService.mainApp.status == .enabled
    }
    static func setEnabled(_ enabled: Bool) async throws {
        guard #available(macOS 13.0, *) else {
            if enabled { throw MediaError("Launch at login is unavailable on Monterey in this build.") }
            return
        }
        if enabled { try SMAppService.mainApp.register() }
        else { try await SMAppService.mainApp.unregister() }
    }
}
