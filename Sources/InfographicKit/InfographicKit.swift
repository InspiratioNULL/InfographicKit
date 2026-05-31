import SwiftUI

/// A single narrated step in a visual explanation.
public struct DemonstrationPhase: Identifiable {
    public static let minimumDuration: TimeInterval = 0.25
    public static let maximumDuration: TimeInterval = 30

    public var id: String
    public var title: String
    public var narration: String
    public var duration: TimeInterval
    public var symbolName: String?
    public var accentColor: Color?

    public init(
        id: String = UUID().uuidString,
        title: String,
        narration: String,
        duration: TimeInterval = 2,
        symbolName: String? = nil,
        accentColor: Color? = nil
    ) {
        self.id = id
        self.title = title
        self.narration = narration
        self.duration = Self.clamped(duration)
        self.symbolName = symbolName
        self.accentColor = accentColor
    }

    public static func clamped(_ duration: TimeInterval) -> TimeInterval {
        min(max(duration, minimumDuration), maximumDuration)
    }
}

/// A chapter in a visual demonstration. Each section owns its own phases and hold time.
public struct DemonstrationSection: Identifiable {
    public static let minimumHoldDuration: TimeInterval = 0
    public static let maximumHoldDuration: TimeInterval = 30

    public var id: String
    public var title: String
    public var subtitle: String
    public var symbolName: String
    public var accentColor: Color
    public var phases: [DemonstrationPhase]
    public var holdDuration: TimeInterval

    public init(
        id: String = UUID().uuidString,
        title: String,
        subtitle: String,
        symbolName: String,
        accentColor: Color,
        phases: [DemonstrationPhase],
        holdDuration: TimeInterval = 1.5
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.accentColor = accentColor
        self.phases = phases.isEmpty ? [
            DemonstrationPhase(
                title: "Start",
                narration: "Add at least one phase to explain this section.",
                duration: 2,
                symbolName: symbolName,
                accentColor: accentColor
            )
        ] : phases
        self.holdDuration = Self.clampedHold(holdDuration)
    }

    public static func clampedHold(_ duration: TimeInterval) -> TimeInterval {
        min(max(duration, minimumHoldDuration), maximumHoldDuration)
    }
}

/// Snapshot passed into your visual closure.
public struct DemonstrationPlaybackState {
    public var sections: [DemonstrationSection]
    public var sectionIndex: Int
    public var phaseIndex: Int
    public var isPlaying: Bool
    public var isLooping: Bool
    public var speed: Double

    public var section: DemonstrationSection { sections[sectionIndex] }
    public var phase: DemonstrationPhase { section.phases[phaseIndex] }
    public var isFirstPhase: Bool { sectionIndex == 0 && phaseIndex == 0 }
    public var isLastPhase: Bool {
        sectionIndex == sections.count - 1 && phaseIndex == section.phases.count - 1
    }

    public func isAt(section id: String, phase phaseID: String? = nil) -> Bool {
        guard section.id == id else { return false }
        guard let phaseID else { return true }
        return phase.id == phaseID
    }
}

/// A theme for demonstration decks and components.
public struct InfographicTheme {
    public var background: Color
    public var surface: Color
    public var elevatedSurface: Color
    public var border: Color
    public var label: Color
    public var secondaryLabel: Color
    public var mutedLabel: Color

    public init(
        background: Color = Color(red: 0.07, green: 0.07, blue: 0.10),
        surface: Color = Color(red: 0.13, green: 0.13, blue: 0.17),
        elevatedSurface: Color = Color(red: 0.19, green: 0.19, blue: 0.25),
        border: Color = Color.white.opacity(0.16),
        label: Color = .white,
        secondaryLabel: Color = Color.white.opacity(0.68),
        mutedLabel: Color = Color.white.opacity(0.42)
    ) {
        self.background = background
        self.surface = surface
        self.elevatedSurface = elevatedSurface
        self.border = border
        self.label = label
        self.secondaryLabel = secondaryLabel
        self.mutedLabel = mutedLabel
    }

    public static let dark = InfographicTheme()
}
