import Foundation

enum CloudError: LocalizedError {
    case signIn, unconfigured, readonly, invalidLink, importUnavailable, invalidResponse
    var errorDescription: String? {
        switch self {
        case .signIn: "Sign in on the You tab to sync or share."
        case .unconfigured: "Cloud services aren’t configured in this build."
        case .readonly: "Only the original recipe owner can edit or gift this recipe."
        case .invalidLink: "This invitation link isn’t valid."
        case .importUnavailable: "Cloud recipe organization isn’t available yet. You can still edit and save your scan."
        case .invalidResponse: "The server returned an unexpected response. Your local draft is safe."
        }
    }
}
