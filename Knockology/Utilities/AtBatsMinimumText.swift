import Foundation

extension Int {
    /// Describes a minimum number of at-bats, such as "At least 5 at-bats".
    var atBatsMinimumText: String {
        switch self {
        case 0: "Any number of at-bats"
        case 1: "At least 1 at-bat"
        default: "At least \(self) at-bats"
        }
    }
}
