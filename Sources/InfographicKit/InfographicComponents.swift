import SwiftUI

public struct InfographicNode: View {
    private let title: String
    private let subtitle: String?
    private let symbolName: String
    private let color: Color
    private let isHighlighted: Bool
    private let isMuted: Bool

    public init(
        _ title: String,
        subtitle: String? = nil,
        symbolName: String = "circle.fill",
        color: Color = .blue,
        isHighlighted: Bool = false,
        isMuted: Bool = false
    ) {
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.color = color
        self.isHighlighted = isHighlighted
        self.isMuted = isMuted
    }

    public var body: some View {
        VStack(spacing: 7) {
            Image(systemName: symbolName)
                .font(.system(size: 20, weight: .semibold))
                .symbolRenderingMode(.hierarchical)

            Text(title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.72)

            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
        }
        .foregroundStyle(isMuted ? color.opacity(0.42) : color)
        .frame(minWidth: 110)
        .padding(.horizontal, 12)
        .padding(.vertical, 11)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(color.opacity(isHighlighted ? 0.22 : 0.12))
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(color.opacity(isHighlighted ? 0.72 : 0.32), lineWidth: isHighlighted ? 1.5 : 1)
                }
        }
        .scaleEffect(isHighlighted ? 1.04 : 1)
        .opacity(isMuted ? 0.55 : 1)
        .animation(.spring(response: 0.32, dampingFraction: 0.78), value: isHighlighted)
        .animation(.easeInOut(duration: 0.22), value: isMuted)
    }
}

public struct InfographicArrow: View {
    public enum Style {
        case solid
        case dashed
        case broken
    }

    private let label: String?
    private let color: Color
    private let style: Style

    public init(label: String? = nil, color: Color = .blue, style: Style = .solid) {
        self.label = label
        self.color = color
        self.style = style
    }

    public var body: some View {
        VStack(spacing: 5) {
            HStack(spacing: 6) {
                lineSegment

                Image(systemName: style == .broken ? "xmark.circle.fill" : "arrow.right.circle.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(color)

                lineSegment
            }

            if let label {
                Text(label)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(color.opacity(0.85))
                    .lineLimit(1)
            }
        }
    }

    private var lineSegment: some View {
        Capsule()
            .fill(style == .dashed ? Color.clear : color.opacity(style == .broken ? 0.24 : 0.72))
            .frame(width: 26, height: 2)
            .overlay {
                if style == .dashed {
                    Capsule()
                        .stroke(color.opacity(0.9), style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                }
            }
    }
}

public struct InfographicCallout: View {
    private let title: String
    private let message: String
    private let symbolName: String
    private let color: Color

    public init(title: String, message: String, symbolName: String = "info.circle.fill", color: Color = .blue) {
        self.title = title
        self.message = message
        self.symbolName = symbolName
        self.color = color
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbolName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                Text(message)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(color.opacity(0.1))
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(color.opacity(0.25), lineWidth: 1)
                }
        }
    }
}

public struct InfographicMetric: View {
    private let label: String
    private let value: String
    private let detail: String?
    private let symbolName: String
    private let color: Color

    public init(
        label: String,
        value: String,
        detail: String? = nil,
        symbolName: String = "chart.bar.fill",
        color: Color = .blue
    ) {
        self.label = label
        self.value = value
        self.detail = detail
        self.symbolName = symbolName
        self.color = color
    }

    public var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbolName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
            if let detail {
                Text(detail)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 13)
        .background {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(color.opacity(0.1))
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(color.opacity(0.24), lineWidth: 1)
                }
        }
    }
}

public struct InfographicBlockGrid: View {
    private let count: Int
    private let active: Set<Int>
    private let shared: Set<Int>
    private let columns: Int
    private let activeColor: Color
    private let sharedColor: Color

    public init(
        count: Int,
        active: Set<Int> = [],
        shared: Set<Int> = [],
        columns: Int = 8,
        activeColor: Color = .orange,
        sharedColor: Color = .green
    ) {
        self.count = max(1, count)
        self.active = active
        self.shared = shared
        self.columns = max(1, columns)
        self.activeColor = activeColor
        self.sharedColor = sharedColor
    }

    public var body: some View {
        let grid = Array(repeating: GridItem(.flexible(), spacing: 5), count: columns)

        LazyVGrid(columns: grid, spacing: 5) {
            ForEach(0..<count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(fill(for: index))
                    .overlay {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .stroke(stroke(for: index), lineWidth: active.contains(index) ? 1.4 : 0.8)
                    }
                    .frame(height: 22)
                    .scaleEffect(active.contains(index) ? 1.08 : 1)
                    .animation(.spring(response: 0.3, dampingFraction: 0.78), value: active)
            }
        }
    }

    private func fill(for index: Int) -> Color {
        if active.contains(index) { return activeColor.opacity(0.58) }
        if shared.contains(index) { return sharedColor.opacity(0.38) }
        return Color.white.opacity(0.08)
    }

    private func stroke(for index: Int) -> Color {
        if active.contains(index) { return activeColor.opacity(0.95) }
        if shared.contains(index) { return sharedColor.opacity(0.7) }
        return Color.white.opacity(0.16)
    }
}
