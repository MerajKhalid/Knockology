import Foundation

extension Bundle {
    /// The version set in the project, such as "1.0".
    var appVersion: String {
        object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
    }
}
