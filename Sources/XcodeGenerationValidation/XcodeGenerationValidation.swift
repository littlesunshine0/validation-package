import Foundation

public enum XcodeGenerationValidation {
    public static let packageName = "XcodeGenerationValidation"
    public static let role = "validation"
}

public struct XcodeGenerationValidationIssue: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let message: String
    public let path: String?

    public init(id: String, message: String, path: String? = nil) {
        self.id = id
        self.message = message
        self.path = path
    }
}
