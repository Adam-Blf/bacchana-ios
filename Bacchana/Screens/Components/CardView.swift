import SwiftUI
import BacchanaCore

/// The signature giant playing card, face shown centered on the paper table.
struct CardView: View {
    let card: Card?
    var isFlipped: Bool = true

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .fill(isFlipped ? Theme.Color.cardFace : Theme.Color.surfaceElevated)

            if isFlipped, let card {
                VStack(spacing: 12) {
                    Text(card.rank.rawValue)
                        .font(Theme.Font.display(56))
                        .foregroundStyle(suitColor(card.suit))
                    Image(systemName: symbolName(card.suit))
                        .font(.system(size: 40))
                        .foregroundStyle(suitColor(card.suit))
                }
            } else {
                Image(systemName: "suit.spade.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(Theme.Color.neon.opacity(0.3))
            }
        }
        .frame(width: 220, height: 320)
        // Hard black offset shadow, no glow (neobrutalist token shadow.brutal-lg).
        .shadow(color: Theme.Color.ink, radius: 0, x: 7, y: 7)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card)
                .stroke(Theme.Color.ink, lineWidth: 2)
        )
        .accessibilityLabel(card.map(accessibilityDescription) ?? "Carte face cachée")
    }

    private func suitColor(_ suit: Suit) -> Color {
        switch suit {
        case .hearts, .diamonds: return Theme.Color.cardRed
        case .clubs, .spades: return Theme.Color.cardInk
        }
    }

    private func symbolName(_ suit: Suit) -> String {
        switch suit {
        case .clubs: return "suit.club.fill"
        case .diamonds: return "suit.diamond.fill"
        case .hearts: return "suit.heart.fill"
        case .spades: return "suit.spade.fill"
        }
    }

    private func accessibilityDescription(_ card: Card) -> String {
        let suitName: String
        switch card.suit {
        case .clubs: suitName = "trèfle"
        case .diamonds: suitName = "carreau"
        case .hearts: suitName = "coeur"
        case .spades: suitName = "pique"
        }
        return "\(card.rank.rawValue) de \(suitName)"
    }
}

/// Turns `card` over once, on appearance. Give it a new `.id` per draw.
///
/// Two layers, each covering half of the turn: a single rotated `CardView`
/// showed the value mirrored during the first half, since its content changes
/// as soon as the state does and not when the edge is passed.
struct FlippingCardView: View {
    let card: Card
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var faceUp = false

    // Just short of a right angle: at exactly 90 the projection is singular.
    private let edge = 89.9
    private var half: Double { Theme.Motion.flip / 2 }

    var body: some View {
        ZStack {
            CardView(card: nil, isFlipped: false)
                .rotation3DEffect(.degrees(faceUp ? edge : 0), axis: (x: 0, y: 1, z: 0))
                .animation(reduceMotion ? nil : .easeIn(duration: half), value: faceUp)
                .opacity(faceUp ? 0 : 1)
                .animation(reduceMotion ? nil : .linear(duration: 0.01).delay(half), value: faceUp)
                .accessibilityHidden(true)

            CardView(card: card)
                .rotation3DEffect(.degrees(faceUp ? 0 : -edge), axis: (x: 0, y: 1, z: 0))
                .animation(reduceMotion ? nil : .easeOut(duration: half).delay(half), value: faceUp)
                .opacity(faceUp ? 1 : 0)
                .animation(reduceMotion ? nil : .linear(duration: 0.01).delay(half), value: faceUp)
        }
        .onAppear { faceUp = true }
    }
}
