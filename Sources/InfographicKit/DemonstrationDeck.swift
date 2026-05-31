import SwiftUI

/// A reusable SwiftUI container for narrated visual demonstrations.
///
/// `DemonstrationDeck` owns playback, phase navigation, replay, speed controls,
/// and editable timing for both phases and section holds. You provide the visual
/// content as a closure that reacts to `DemonstrationPlaybackState`.
public struct DemonstrationDeck<Visual: View>: View {
    @State private var sections: [DemonstrationSection]
    @State private var sectionIndex: Int
    @State private var phaseIndex: Int
    @State private var isPlaying: Bool
    @State private var isLooping: Bool
    @State private var speed: Double
    @State private var playbackToken = UUID()
    @State private var showsTiming = true

    private let title: String
    private let subtitle: String
    private let theme: InfographicTheme
    private let visual: (DemonstrationPlaybackState) -> Visual

    public init(
        title: String,
        subtitle: String = "",
        sections: [DemonstrationSection],
        startSection: Int = 0,
        startPhase: Int = 0,
        autoStart: Bool = true,
        loop: Bool = true,
        speed: Double = 1,
        theme: InfographicTheme = .dark,
        @ViewBuilder visual: @escaping (DemonstrationPlaybackState) -> Visual
    ) {
        let safeSections = sections.isEmpty ? [
            DemonstrationSection(
                title: "Empty Demonstration",
                subtitle: "Add sections to begin.",
                symbolName: "rectangle.stack",
                accentColor: .blue,
                phases: [
                    DemonstrationPhase(
                        title: "No phases",
                        narration: "Create one or more phases for this section."
                    )
                ]
            )
        ] : sections

        let safeSection = min(max(startSection, 0), safeSections.count - 1)

        self.title = title
        self.subtitle = subtitle
        self._sections = State(initialValue: safeSections)
        self._sectionIndex = State(initialValue: safeSection)
        self._phaseIndex = State(initialValue: min(max(startPhase, 0), safeSections[safeSection].phases.count - 1))
        self._isPlaying = State(initialValue: autoStart)
        self._isLooping = State(initialValue: loop)
        self._speed = State(initialValue: min(max(speed, 0.25), 4))
        self.theme = theme
        self.visual = visual
    }

    public var body: some View {
        ZStack {
            theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                Divider()
                    .background(theme.border)

                ScrollView {
                    VStack(spacing: 16) {
                        sectionHeader
                        visualCanvas
                        phaseRail
                        narration
                        playbackControls

                        if showsTiming {
                            timingEditor
                        }
                    }
                    .padding(20)
                }
            }
        }
        .foregroundStyle(theme.label)
        .preferredColorScheme(.dark)
        .task(id: playbackToken) { await playbackLoop() }
    }

    private var playbackState: DemonstrationPlaybackState {
        DemonstrationPlaybackState(
            sections: sections,
            sectionIndex: sectionIndex,
            phaseIndex: phaseIndex,
            isPlaying: isPlaying,
            isLooping: isLooping,
            speed: speed
        )
    }

    private var currentSection: DemonstrationSection { sections[sectionIndex] }
    private var currentPhase: DemonstrationPhase { currentSection.phases[phaseIndex] }
    private var currentAccent: Color { currentPhase.accentColor ?? currentSection.accentColor }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 22, weight: .bold, design: .rounded))

                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.system(size: 13))
                            .foregroundStyle(theme.secondaryLabel)
                    }
                }

                Spacer()

                Button {
                    showsTiming.toggle()
                } label: {
                    Label(showsTiming ? "Hide Timing" : "Timing", systemImage: "timer")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.bordered)
                .tint(currentAccent)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(sections.indices, id: \.self) { index in
                        sectionTab(index)
                    }
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
    }

    private func sectionTab(_ index: Int) -> some View {
        let section = sections[index]
        let selected = index == sectionIndex

        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                sectionIndex = index
                phaseIndex = 0
                restartPlayback()
            }
        } label: {
            HStack(spacing: 7) {
                Image(systemName: section.symbolName)
                Text(section.title)
            }
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(selected ? section.accentColor : theme.secondaryLabel)
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(selected ? section.accentColor.opacity(0.14) : Color.clear)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(selected ? section.accentColor.opacity(0.42) : theme.border, lineWidth: 1)
                    }
            }
        }
        .buttonStyle(.plain)
    }

    private var sectionHeader: some View {
        VStack(spacing: 7) {
            Label(currentSection.title, systemImage: currentSection.symbolName)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(currentSection.accentColor)

            Text(currentSection.subtitle)
                .font(.system(size: 14))
                .foregroundStyle(theme.secondaryLabel)
                .multilineTextAlignment(.center)
        }
    }

    private var visualCanvas: some View {
        visual(playbackState)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 260)
            .padding(16)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(theme.surface)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(currentAccent.opacity(0.24), lineWidth: 1)
                    }
            }
            .animation(.spring(response: 0.38, dampingFraction: 0.82), value: sectionIndex)
            .animation(.easeInOut(duration: 0.24), value: phaseIndex)
    }

    private var phaseRail: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Phases")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.mutedLabel)

                Spacer()

                Text("\(phaseIndex + 1) of \(currentSection.phases.count)")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(theme.mutedLabel)
            }

            HStack(spacing: 8) {
                ForEach(currentSection.phases.indices, id: \.self) { index in
                    phaseButton(index)
                }
            }
        }
    }

    private func phaseButton(_ index: Int) -> some View {
        let phase = currentSection.phases[index]
        let selected = index == phaseIndex
        let color = phase.accentColor ?? currentSection.accentColor

        return Button {
            withAnimation(.easeInOut(duration: 0.22)) {
                phaseIndex = index
                restartPlayback()
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: phase.symbolName ?? "\(index + 1).circle")
                    .font(.system(size: 13, weight: .semibold))
                Text(phase.title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundStyle(selected ? color : theme.secondaryLabel)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(selected ? color.opacity(0.16) : theme.elevatedSurface.opacity(0.55))
            }
            .overlay(alignment: .bottom) {
                Capsule()
                    .fill(selected ? color : theme.border)
                    .frame(height: 3)
            }
        }
        .buttonStyle(.plain)
    }

    private var narration: some View {
        Text(currentPhase.narration)
            .font(.system(size: 15))
            .foregroundStyle(theme.secondaryLabel)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .id("\(currentSection.id)-\(currentPhase.id)")
            .transition(.opacity.combined(with: .move(edge: .bottom)))
    }

    private var playbackControls: some View {
        HStack(spacing: 10) {
            Button { previousPhase() } label: {
                Image(systemName: "backward.end.fill")
            }
            .disabled(playbackState.isFirstPhase)

            Button {
                isPlaying.toggle()
                restartPlayback()
            } label: {
                Label(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill")
            }
            .buttonStyle(.borderedProminent)
            .tint(currentAccent)

            Button { nextPhase(manual: true) } label: {
                Image(systemName: "forward.end.fill")
            }
            .disabled(!isLooping && playbackState.isLastPhase)

            Button {
                phaseIndex = 0
                restartPlayback()
            } label: {
                Label("Replay Section", systemImage: "arrow.counterclockwise")
            }

            Toggle("Loop", isOn: $isLooping)
                .toggleStyle(.switch)
                .tint(currentAccent)
                .fixedSize()

            Spacer(minLength: 8)

            Text("Speed")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(theme.mutedLabel)

            Slider(value: $speed, in: 0.25...4, step: 0.25)
                .frame(maxWidth: 160)
                .tint(currentAccent)

            Text("\(speed, specifier: "%.2g")x")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundStyle(theme.secondaryLabel)
                .frame(width: 42, alignment: .trailing)
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
    }

    private var timingEditor: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Timing", systemImage: "timer")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(currentAccent)

                Spacer()

                Stepper(value: holdBinding, in: 0...30, step: 0.25) {
                    Text("Section hold \(currentSection.holdDuration, specifier: "%.2g")s")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(theme.secondaryLabel)
                }
                .fixedSize()
            }

            ForEach(currentSection.phases.indices, id: \.self) { index in
                phaseTimingRow(index)
            }
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(theme.elevatedSurface.opacity(0.72))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(theme.border, lineWidth: 1)
                }
        }
    }

    private func phaseTimingRow(_ index: Int) -> some View {
        let phase = currentSection.phases[index]
        let color = phase.accentColor ?? currentSection.accentColor

        return HStack(spacing: 10) {
            Image(systemName: phase.symbolName ?? "\(index + 1).circle")
                .foregroundStyle(color)
                .frame(width: 20)

            VStack(alignment: .leading, spacing: 2) {
                Text(phase.title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                Text(phase.narration)
                    .font(.system(size: 11))
                    .lineLimit(1)
                    .foregroundStyle(theme.mutedLabel)
            }

            Spacer()

            Stepper(value: durationBinding(for: index), in: 0.25...30, step: 0.25) {
                Text("\(phase.duration, specifier: "%.2g")s")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(theme.secondaryLabel)
                    .frame(width: 48, alignment: .trailing)
            }
            .fixedSize()
        }
        .padding(.vertical, 4)
    }

    private var holdBinding: Binding<TimeInterval> {
        Binding {
            currentSection.holdDuration
        } set: { newValue in
            sections[sectionIndex].holdDuration = DemonstrationSection.clampedHold(newValue)
            restartPlayback()
        }
    }

    private func durationBinding(for index: Int) -> Binding<TimeInterval> {
        Binding {
            sections[sectionIndex].phases[index].duration
        } set: { newValue in
            sections[sectionIndex].phases[index].duration = DemonstrationPhase.clamped(newValue)
            restartPlayback()
        }
    }

    private func restartPlayback() {
        playbackToken = UUID()
    }

    private func previousPhase() {
        withAnimation(.easeInOut(duration: 0.22)) {
            if phaseIndex > 0 {
                phaseIndex -= 1
            } else if sectionIndex > 0 {
                sectionIndex -= 1
                phaseIndex = sections[sectionIndex].phases.count - 1
            }
        }
        restartPlayback()
    }

    private func nextPhase(manual: Bool = false) {
        withAnimation(.easeInOut(duration: 0.22)) {
            if phaseIndex < currentSection.phases.count - 1 {
                phaseIndex += 1
            } else if sectionIndex < sections.count - 1 {
                sectionIndex += 1
                phaseIndex = 0
            } else if isLooping {
                sectionIndex = 0
                phaseIndex = 0
            } else if manual {
                isPlaying = false
            }
        }
        restartPlayback()
    }

    private func playbackDelay() -> TimeInterval {
        let section = currentSection
        let phase = section.phases[phaseIndex]
        let hold = phaseIndex == section.phases.count - 1 ? section.holdDuration : 0
        return max(0.05, (phase.duration + hold) / speed)
    }

    private func playbackLoop() async {
        while !Task.isCancelled {
            let shouldPlay = await MainActor.run { isPlaying }
            guard shouldPlay else {
                try? await Task.sleep(nanoseconds: 100_000_000)
                continue
            }

            let delay = await MainActor.run { playbackDelay() }
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))

            guard !Task.isCancelled else { return }

            await MainActor.run {
                if playbackState.isLastPhase && !isLooping {
                    isPlaying = false
                } else {
                    nextPhase()
                }
            }
        }
    }
}

#Preview {
    DemonstrationDeck(
        title: "Example",
        subtitle: "Reusable timed visual explanation",
        sections: [
            DemonstrationSection(
                title: "Concept",
                subtitle: "Move through phases with editable timing.",
                symbolName: "sparkles",
                accentColor: .cyan,
                phases: [
                    DemonstrationPhase(title: "Start", narration: "Introduce the core object.", duration: 1.5),
                    DemonstrationPhase(title: "Change", narration: "Show the transformation.", duration: 1.5),
                ]
            )
        ]
    ) { state in
        InfographicCallout(
            title: state.phase.title,
            message: state.phase.narration,
            symbolName: state.phase.symbolName ?? "sparkles",
            color: state.section.accentColor
        )
    }
    .frame(width: 760, height: 680)
}
