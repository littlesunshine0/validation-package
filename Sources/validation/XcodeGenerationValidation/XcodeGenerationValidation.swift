import Foundation

public enum XcodeGenerationValidation {
    public static let packageName = "XcodeGenerationValidation"
    public static let role = "validation"
    public static let currentSchemaVersion = 1
}

public enum XcodeGenerationValidationSeverity: String, Codable, Hashable, Sendable, CaseIterable {
    case info
    case warning
    case error
    case critical

    public var isFailure: Bool {
        switch self {
        case .info, .warning:
            return false
        case .error, .critical:
            return true
        }
    }
}

public enum XcodeGenerationValidationCategory: String, Codable, Hashable, Sendable, CaseIterable {
    case package
    case target
    case product
    case dependency
    case sourceFile
    case resource
    case buildSetting
    case projectStructure
    case xcodeScheme
    case unknown
}

public struct XcodeGenerationValidationLocation: Codable, Hashable, Sendable {
    public let path: String
    public let line: Int?
    public let column: Int?

    public init(path: String, line: Int? = nil, column: Int? = nil) {
        self.path = path
        self.line = line
        self.column = column
    }

    public var displayDescription: String {
        var description = path

        if let line {
            description += ":\(line)"
        }

        if let column {
            description += ":\(column)"
        }

        return description
    }
}

public struct XcodeGenerationValidationIssue: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let message: String
    public let path: String?
    public let severity: XcodeGenerationValidationSeverity
    public let category: XcodeGenerationValidationCategory
    public let location: XcodeGenerationValidationLocation?
    public let suggestedFix: String?
    public let metadata: [String: String]

    public init(
        id: String,
        message: String,
        path: String? = nil,
        severity: XcodeGenerationValidationSeverity = .error,
        category: XcodeGenerationValidationCategory = .unknown,
        location: XcodeGenerationValidationLocation? = nil,
        suggestedFix: String? = nil,
        metadata: [String: String] = [:]
    ) {
        self.id = id
        self.message = message
        self.path = path ?? location?.path
        self.severity = severity
        self.category = category
        self.location = location
        self.suggestedFix = suggestedFix
        self.metadata = metadata
    }
}

public extension XcodeGenerationValidationIssue {
    static func info(
        id: String,
        message: String,
        path: String? = nil,
        category: XcodeGenerationValidationCategory = .unknown,
        suggestedFix: String? = nil,
        metadata: [String: String] = [:]
    ) -> Self {
        Self(
            id: id,
            message: message,
            path: path,
            severity: .info,
            category: category,
            suggestedFix: suggestedFix,
            metadata: metadata
        )
    }

    static func warning(
        id: String,
        message: String,
        path: String? = nil,
        category: XcodeGenerationValidationCategory = .unknown,
        suggestedFix: String? = nil,
        metadata: [String: String] = [:]
    ) -> Self {
        Self(
            id: id,
            message: message,
            path: path,
            severity: .warning,
            category: category,
            suggestedFix: suggestedFix,
            metadata: metadata
        )
    }

    static func error(
        id: String,
        message: String,
        path: String? = nil,
        category: XcodeGenerationValidationCategory = .unknown,
        suggestedFix: String? = nil,
        metadata: [String: String] = [:]
    ) -> Self {
        Self(
            id: id,
            message: message,
            path: path,
            severity: .error,
            category: category,
            suggestedFix: suggestedFix,
            metadata: metadata
        )
    }

    static func critical(
        id: String,
        message: String,
        path: String? = nil,
        category: XcodeGenerationValidationCategory = .unknown,
        suggestedFix: String? = nil,
        metadata: [String: String] = [:]
    ) -> Self {
        Self(
            id: id,
            message: message,
            path: path,
            severity: .critical,
            category: category,
            suggestedFix: suggestedFix,
            metadata: metadata
        )
    }
}

public struct XcodeGenerationValidationReport: Codable, Hashable, Sendable {
    public let packageName: String
    public let schemaVersion: Int
    public let generatedAt: Date
    public let issues: [XcodeGenerationValidationIssue]

    public init(
        packageName: String = XcodeGenerationValidation.packageName,
        schemaVersion: Int = XcodeGenerationValidation.currentSchemaVersion,
        generatedAt: Date = Date(),
        issues: [XcodeGenerationValidationIssue] = []
    ) {
        self.packageName = packageName
        self.schemaVersion = schemaVersion
        self.generatedAt = generatedAt
        self.issues = issues
    }

    public var hasFailures: Bool {
        issues.contains { $0.severity.isFailure }
    }

    public var errors: [XcodeGenerationValidationIssue] {
        issues.filter { $0.severity == .error }
    }

    public var warnings: [XcodeGenerationValidationIssue] {
        issues.filter { $0.severity == .warning }
    }

    public var criticalIssues: [XcodeGenerationValidationIssue] {
        issues.filter { $0.severity == .critical }
    }

    public var issuesByCategory: [XcodeGenerationValidationCategory: [XcodeGenerationValidationIssue]] {
        Dictionary(grouping: issues, by: \.category)
    }
}
