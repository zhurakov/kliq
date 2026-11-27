import AppKit
import CoreGraphics

/// Only the public Input Monitoring API is used. No AX trust or TCC resets.
@MainActor
final class InputPermissionManager {
    private(set) var isTrusted = CGPreflightListenEventAccess()
    var onChange: ((Bool) -> Void)?
    private var timer: Timer?

    func requestAccess() {
        _ = CGRequestListenEventAccess()
        refresh()
    }

    func startPolling(interval: TimeInterval = 1) {
        stopPolling()
        refresh()
        // Poll even after a grant, so revocation stops the tap promptly.
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in self?.refresh() }
        }
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    func refresh() {
        let granted = CGPreflightListenEventAccess()
        guard granted != isTrusted else { return }
        isTrusted = granted
        onChange?(granted)
    }

    func openSystemSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }
}
