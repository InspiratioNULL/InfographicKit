import InfographicKit
import SwiftUI

@main
struct LinkEducationDemoApp: App {
    var body: some Scene {
        WindowGroup {
            LinkEducationDemoView()
                .frame(minWidth: 760, minHeight: 720)
        }
    }
}

struct LinkEducationDemoView: View {
    var body: some View {
        DemonstrationDeck(
            title: "Link Education Demo",
            subtitle: "A reusable InfographicKit demonstration explaining filesystem link strategies.",
            sections: LinkEducationContent.sections
        ) { state in
            LinkEducationVisual(state: state)
        }
    }
}

private enum LinkEducationContent {
    static let hard = Color(red: 0.40, green: 0.65, blue: 1.00)
    static let symlink = Color(red: 1.00, green: 0.65, blue: 0.25)
    static let clone = Color(red: 0.25, green: 0.88, blue: 0.58)
    static let gold = Color(red: 1.00, green: 0.82, blue: 0.22)
    static let danger = Color(red: 1.00, green: 0.35, blue: 0.35)

    static let sections: [DemonstrationSection] = [
        DemonstrationSection(
            id: "hard-links",
            title: "Hard Links",
            subtitle: "Multiple names point at the same inode and data blocks.",
            symbolName: "link",
            accentColor: hard,
            phases: [
                DemonstrationPhase(
                    id: "one-name",
                    title: "One Name",
                    narration: "A regular file starts as one directory entry pointing to one inode.",
                    duration: 1.5,
                    symbolName: "doc.fill",
                    accentColor: hard
                ),
                DemonstrationPhase(
                    id: "same-inode",
                    title: "Same Inode",
                    narration: "A second hard link adds a new name to the same inode. No file data is copied.",
                    duration: 2,
                    symbolName: "link.badge.plus",
                    accentColor: hard
                ),
                DemonstrationPhase(
                    id: "delete-name",
                    title: "Delete Name",
                    narration: "Removing one name decrements the reference count. The data stays until every name is gone.",
                    duration: 2.25,
                    symbolName: "trash",
                    accentColor: danger
                ),
            ],
            holdDuration: 1
        ),
        DemonstrationSection(
            id: "symlinks",
            title: "Symlinks",
            subtitle: "A tiny path file points to a target that can move outside the current folder.",
            symbolName: "arrow.uturn.right",
            accentColor: symlink,
            phases: [
                DemonstrationPhase(
                    id: "path",
                    title: "Path File",
                    narration: "A symlink stores a path string instead of pointing directly at file data.",
                    duration: 1.5,
                    symbolName: "text.quote",
                    accentColor: symlink
                ),
                DemonstrationPhase(
                    id: "resolve",
                    title: "Resolve",
                    narration: "The operating system follows that path each time the link is opened.",
                    duration: 1.75,
                    symbolName: "arrow.right.circle.fill",
                    accentColor: symlink
                ),
                DemonstrationPhase(
                    id: "broken",
                    title: "Dangling",
                    narration: "If the target is moved or deleted, the symlink still exists but resolves to nothing.",
                    duration: 2.25,
                    symbolName: "exclamationmark.triangle.fill",
                    accentColor: danger
                ),
            ],
            holdDuration: 1
        ),
        DemonstrationSection(
            id: "apfs-clones",
            title: "APFS Clones",
            subtitle: "Independent files share unchanged blocks until copy-on-write needs a private block.",
            symbolName: "doc.on.doc.fill",
            accentColor: clone,
            phases: [
                DemonstrationPhase(
                    id: "original",
                    title: "Original",
                    narration: "APFS tracks file content as blocks. The original owns the initial block set.",
                    duration: 1.5,
                    symbolName: "photo.fill",
                    accentColor: clone
                ),
                DemonstrationPhase(
                    id: "instant",
                    title: "Instant Clone",
                    narration: "Cloning creates independent file metadata while the physical blocks remain shared.",
                    duration: 2,
                    symbolName: "bolt.fill",
                    accentColor: clone
                ),
                DemonstrationPhase(
                    id: "cow",
                    title: "Copy-on-Write",
                    narration: "When the clone changes, APFS copies only the modified blocks and keeps the rest shared.",
                    duration: 2.5,
                    symbolName: "pencil.and.scribble",
                    accentColor: gold
                ),
            ],
            holdDuration: 1.25
        ),
        DemonstrationSection(
            id: "comparison",
            title: "Compare",
            subtitle: "Pick the mechanism that matches the behavior you need.",
            symbolName: "chart.bar.xaxis",
            accentColor: gold,
            phases: [
                DemonstrationPhase(
                    id: "space",
                    title: "Space",
                    narration: "Hard links and APFS clones avoid immediate duplicate data. Symlinks are only pointers.",
                    duration: 1.75,
                    symbolName: "externaldrive.badge.minus",
                    accentColor: clone
                ),
                DemonstrationPhase(
                    id: "safety",
                    title: "Safety",
                    narration: "APFS clones behave like normal independent files, while symlinks can become dangling.",
                    duration: 2,
                    symbolName: "checkmark.shield.fill",
                    accentColor: gold
                ),
                DemonstrationPhase(
                    id: "rule",
                    title: "Rule",
                    narration: "Use clones for independent duplicates, hard links for shared identity, and symlinks for path aliases.",
                    duration: 2.25,
                    symbolName: "lightbulb.fill",
                    accentColor: gold
                ),
            ],
            holdDuration: 2
        ),
    ]
}

private struct LinkEducationVisual: View {
    let state: DemonstrationPlaybackState

    var body: some View {
        switch state.section.id {
        case "hard-links":
            HardLinkVisual(state: state)
        case "symlinks":
            SymlinkVisual(state: state)
        case "apfs-clones":
            CloneVisual(state: state)
        default:
            ComparisonVisual(state: state)
        }
    }
}

private struct HardLinkVisual: View {
    let state: DemonstrationPlaybackState

    private var phase: Int { state.phaseIndex }

    var body: some View {
        VStack(spacing: 22) {
            HStack(spacing: 12) {
                InfographicNode("photo.jpg", subtitle: "name 1", symbolName: "doc.fill", color: LinkEducationContent.hard, isHighlighted: phase == 0)

                if phase >= 1 {
                    InfographicNode("backup.jpg", subtitle: "name 2", symbolName: "doc.fill", color: LinkEducationContent.hard, isHighlighted: phase == 1)
                }

                if phase >= 2 {
                    InfographicNode("old-name.jpg", subtitle: "removed", symbolName: "trash.fill", color: LinkEducationContent.danger, isMuted: true)
                }
            }

            InfographicArrow(label: phase >= 1 ? "same inode" : "directory entry", color: LinkEducationContent.hard)

            InfographicNode(
                "inode #42",
                subtitle: "refcount \(phase >= 2 ? 2 : phase >= 1 ? 2 : 1)",
                symbolName: "server.rack",
                color: LinkEducationContent.hard,
                isHighlighted: phase >= 1
            )

            InfographicBlockGrid(count: 8, shared: Set(0..<8), columns: 8, sharedColor: LinkEducationContent.hard)
                .frame(maxWidth: 360)
        }
    }
}

private struct SymlinkVisual: View {
    let state: DemonstrationPlaybackState

    private var phase: Int { state.phaseIndex }
    private var broken: Bool { phase >= 2 }

    var body: some View {
        VStack(spacing: 22) {
            HStack(spacing: 18) {
                InfographicNode(
                    "shortcut.jpg",
                    subtitle: "../photos/photo.jpg",
                    symbolName: broken ? "exclamationmark.triangle.fill" : "arrow.uturn.right.circle.fill",
                    color: broken ? LinkEducationContent.danger : LinkEducationContent.symlink,
                    isHighlighted: phase == 0 || broken
                )

                InfographicArrow(
                    label: phase >= 1 ? "resolve path" : "stored path",
                    color: broken ? LinkEducationContent.danger : LinkEducationContent.symlink,
                    style: broken ? .broken : .dashed
                )

                InfographicNode(
                    "photo.jpg",
                    subtitle: broken ? "missing target" : "target file",
                    symbolName: "photo.fill",
                    color: broken ? LinkEducationContent.danger : LinkEducationContent.symlink,
                    isHighlighted: phase == 1,
                    isMuted: broken
                )
            }

            HStack(spacing: 12) {
                InfographicMetric(label: "Stored data", value: "path", detail: "not blocks", symbolName: "text.quote", color: LinkEducationContent.symlink)
                InfographicMetric(label: "Can cross volumes", value: "yes", detail: "path based", symbolName: "externaldrive.connected.to.line.below", color: LinkEducationContent.gold)
                InfographicMetric(label: "Broken target", value: broken ? "error" : "ok", detail: broken ? "dangling" : "resolves", symbolName: "exclamationmark.triangle.fill", color: broken ? LinkEducationContent.danger : LinkEducationContent.symlink)
            }
        }
    }
}

private struct CloneVisual: View {
    let state: DemonstrationPlaybackState

    private var phase: Int { state.phaseIndex }
    private var copiedBlocks: Set<Int> { phase >= 2 ? [1, 5] : [] }

    var body: some View {
        VStack(spacing: 22) {
            HStack(spacing: 18) {
                InfographicNode("photo.jpg", subtitle: "original", symbolName: "photo.fill", color: LinkEducationContent.clone, isHighlighted: phase == 0)

                if phase >= 1 {
                    InfographicArrow(label: phase == 1 ? "metadata only" : "edit clone", color: phase >= 2 ? LinkEducationContent.gold : LinkEducationContent.clone)
                    InfographicNode(
                        "photo-copy.jpg",
                        subtitle: phase >= 2 ? "+2 private blocks" : "0 extra blocks",
                        symbolName: "doc.on.doc.fill",
                        color: phase >= 2 ? LinkEducationContent.gold : LinkEducationContent.clone,
                        isHighlighted: phase >= 1
                    )
                }
            }

            InfographicBlockGrid(
                count: 8,
                active: copiedBlocks,
                shared: Set(0..<8).subtracting(copiedBlocks),
                columns: 8,
                activeColor: LinkEducationContent.gold,
                sharedColor: LinkEducationContent.clone
            )
            .frame(maxWidth: 380)

            HStack(spacing: 12) {
                InfographicMetric(label: "Creation", value: "instant", detail: "metadata", symbolName: "bolt.fill", color: LinkEducationContent.clone)
                InfographicMetric(label: "Extra space", value: phase >= 2 ? "2/8" : "0/8", detail: "blocks copied", symbolName: "externaldrive.badge.minus", color: phase >= 2 ? LinkEducationContent.gold : LinkEducationContent.clone)
                InfographicMetric(label: "Independence", value: "full", detail: "normal file", symbolName: "checkmark.shield.fill", color: LinkEducationContent.clone)
            }
        }
    }
}

private struct ComparisonVisual: View {
    let state: DemonstrationPlaybackState

    private var phase: Int { state.phaseIndex }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                InfographicMetric(label: "Hard links", value: "shared", detail: "same inode", symbolName: "link", color: LinkEducationContent.hard)
                InfographicMetric(label: "Symlinks", value: "alias", detail: "path target", symbolName: "arrow.uturn.right", color: LinkEducationContent.symlink)
                InfographicMetric(label: "APFS clones", value: "copy", detail: "CoW blocks", symbolName: "doc.on.doc.fill", color: LinkEducationContent.clone)
            }

            InfographicCallout(
                title: phase == 0 ? "Space" : phase == 1 ? "Safety" : "Rule of thumb",
                message: state.phase.narration,
                symbolName: state.phase.symbolName ?? "lightbulb.fill",
                color: state.phase.accentColor ?? state.section.accentColor
            )
        }
    }
}
