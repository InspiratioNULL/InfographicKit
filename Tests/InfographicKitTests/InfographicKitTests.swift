import XCTest
@testable import InfographicKit

final class InfographicKitTests: XCTestCase {

    func testPhaseDurationIsClamped() {
        XCTAssertEqual(DemonstrationPhase.clamped(-1), DemonstrationPhase.minimumDuration)
        XCTAssertEqual(DemonstrationPhase.clamped(99), DemonstrationPhase.maximumDuration)
        XCTAssertEqual(DemonstrationPhase.clamped(2.5), 2.5)
    }

    func testSectionProvidesFallbackPhaseWhenEmpty() {
        let section = DemonstrationSection(
            title: "Empty",
            subtitle: "No user phases",
            symbolName: "sparkles",
            accentColor: .blue,
            phases: []
        )

        XCTAssertEqual(section.phases.count, 1)
        XCTAssertEqual(section.phases[0].title, "Start")
    }

    func testSectionHoldIsClamped() {
        let low = DemonstrationSection(
            title: "Low",
            subtitle: "",
            symbolName: "timer",
            accentColor: .blue,
            phases: [DemonstrationPhase(title: "A", narration: "B")],
            holdDuration: -3
        )

        let high = DemonstrationSection(
            title: "High",
            subtitle: "",
            symbolName: "timer",
            accentColor: .blue,
            phases: [DemonstrationPhase(title: "A", narration: "B")],
            holdDuration: 99
        )

        XCTAssertEqual(low.holdDuration, DemonstrationSection.minimumHoldDuration)
        XCTAssertEqual(high.holdDuration, DemonstrationSection.maximumHoldDuration)
    }
}
