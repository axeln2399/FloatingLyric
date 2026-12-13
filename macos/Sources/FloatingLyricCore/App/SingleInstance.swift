import AppKit

/// Keeps a second copy of the app from running alongside the first.
///
/// Two copies (say, the installed app and a fresh `dist/` build) each add
/// their own menu bar item and draw their own lyrics, so the user sees two
/// menu bar icons and the island and the window at the same time.
public enum SingleInstance {
    public struct RunningCopy: Equatable {
        public let pid: pid_t
        public let bundleID: String?
        public let isTerminated: Bool

        public init(pid: pid_t, bundleID: String?, isTerminated: Bool = false) {
            self.pid = pid
            self.bundleID = bundleID
            self.isTerminated = isTerminated
        }
    }

    /// Another live copy with our bundle ID, if there is one. If we have no
    /// bundle ID (e.g. `swift run` outside a .app), there is nothing to match.
    public static func existingCopy(ownPID: pid_t,
                                    ownBundleID: String?,
                                    running: [RunningCopy]) -> RunningCopy? {
        guard let ownBundleID else { return nil }
        return running.first {
            $0.pid != ownPID && $0.bundleID == ownBundleID && !$0.isTerminated
        }
    }

    /// Returns true if another copy is already running. That copy is
    /// activated, and the caller should exit without starting up.
    @MainActor
    public static func yieldToExistingCopy() -> Bool {
        let apps = NSWorkspace.shared.runningApplications
        let copies = apps.map {
            RunningCopy(pid: $0.processIdentifier,
                        bundleID: $0.bundleIdentifier,
                        isTerminated: $0.isTerminated)
        }
        guard let other = existingCopy(ownPID: ProcessInfo.processInfo.processIdentifier,
                                       ownBundleID: Bundle.main.bundleIdentifier,
                                       running: copies) else { return false }
        apps.first { $0.processIdentifier == other.pid }?.activate()
        return true
    }
}
