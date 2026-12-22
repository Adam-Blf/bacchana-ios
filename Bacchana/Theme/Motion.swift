import SwiftUI

// Shared motion vocabulary, mirrors `src/components/ui/Mouvement.tsx` (web)
// and `ui/motion/Motion.kt` (Android).
//
// - Nothing loops: each animation answers one event and stops.
// - Entrances only, never a cross-fade between phases: Le Pilori and Le
//   Tableau d'Honneur show a secret on one phase, and an exit animation would
//   keep it on screen while the phone is already changing hands.
// - "Reduce Motion" shows the final state at once.

private struct EntranceModifier: ViewModifier {
    let index: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    func body(content: Content) -> some View {
        let settled = shown || reduceMotion
        content
            .opacity(settled ? 1 : 0)
            .offset(y: settled ? 0 : 20)
            .onAppear {
                withAnimation(.easeOut(duration: Theme.Motion.base).delay(Double(min(index, 6)) * 0.05)) {
                    shown = true
                }
            }
    }
}

private struct StampModifier: ViewModifier {
    let delay: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var landed = false

    func body(content: Content) -> some View {
        let settled = landed || reduceMotion
        content
            .scaleEffect(settled ? 1 : 1.5)
            .rotationEffect(.degrees(settled ? 0 : -6))
            .opacity(settled ? 1 : 0)
            .onAppear {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.55).delay(delay)) {
                    landed = true
                }
            }
    }
}

private struct RollingModifier: ViewModifier {
    let value: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .contentTransition(.numericText(value: Double(value)))
            .animation(reduceMotion ? nil : .snappy(duration: Theme.Motion.base), value: value)
    }
}

extension View {
    /// Rises into place each time `key` changes. `index` staggers a list.
    func entrance<Key: Hashable>(_ key: Key, index: Int = 0) -> some View {
        modifier(EntranceModifier(index: index)).id(key)
    }

    /// Slams onto the table like a rubber stamp: verdicts and outcomes.
    func stamp<Key: Hashable>(_ key: Key, delay: Double = 0) -> some View {
        modifier(StampModifier(delay: delay)).id(key)
    }

    /// Rolls the digits of a `Text` when `value` changes.
    func rolling(_ value: Int) -> some View {
        modifier(RollingModifier(value: value))
    }
}

/// Gives way under the finger.
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PressableLabel(configuration: configuration)
    }

    private struct PressableLabel: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            configuration.label
                .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
                .opacity(configuration.isPressed ? 0.85 : 1)
                .animation(
                    reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.6),
                    value: configuration.isPressed
                )
        }
    }
}
