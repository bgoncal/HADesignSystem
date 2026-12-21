import Foundation

/// An integration as a row of ``HAStartupProgressList`` names it.
public struct HAStartupProgressItem: Identifiable, Equatable, Sendable {
    /// What tells it apart from the others: the integration's domain.
    public let id: String
    public let name: String
    /// How long its setup has taken, written out ("8.5 s"). `nil` for an integration that failed
    /// to set up, which is marked as failed instead.
    public let duration: String?

    public init(id: String, name: String, duration: String? = nil) {
        self.id = id
        self.name = name
        self.duration = duration
    }
}
