import Foundation

/// Read-only location check for login-item availability. Never modifies quarantine.
enum InstallLocation {
    static var isOutsideApplications: Bool {
        let path = Bundle.main.bundlePath
        return path.hasPrefix("/Volumes/") || path.contains("/AppTranslocation/")
    }
}
