import SwiftUI
import BacchanaCore

struct BorderlandView: View {
    @EnvironmentObject private var appState: AppState

    @State private var engine: BorderlandEngine?
    @State private var currentCard: Card?
    @State private var lastPenalty: PenaltyResult?
    /// Identity of the card on the table: each draw is a new card to turn over.
    /// A boolean reset and set again in the same update never animated, so
    /// only the first card of the game used to flip.
    @State private var drawCount = 0

    var body: some View {
        VStack(spacing: 24) {
            header

            Spacer()

            if let currentCard {
                FlippingCardView(card: currentCard)
                    .id(drawCount)
            } else {
                CardView(card: nil, isFlipped: false)
            }

            if let penalty = lastPenalty {
                Text(penalty.displayText)
                    .font(Theme.Font.mono(18, weight: .bold))
                    .foregroundStyle(penalty.unit == .majorPenalty ? Theme.Color.neon : Theme.Color.ink)
                    // Lands once the card is face up, never before.
                    .stamp(drawCount, delay: Theme.Motion.flip)
            }

            Spacer()

            drawButton
        }
        .padding(20)
        .onAppear(perform: setupIfNeeded)
    }

    private var header: some View {
        HStack {
            Button {
                appState.route = .hub
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(Theme.Color.ink)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Retour au hub")

            Spacer()

            if let engine {
                Text(engine.currentPlayer.name.uppercased())
                    .font(Theme.Font.body(15, weight: .bold))
                    .foregroundStyle(Theme.Color.ink)
            }

            Spacer()

            Button {
                appState.route = .recap
            } label: {
                Text("Récap")
                    .font(Theme.Font.body(13, weight: .medium))
                    .foregroundStyle(Theme.Color.inkSecondary)
            }
            .frame(minHeight: 44)
        }
    }

    private var drawButton: some View {
        Button(action: drawCard) {
            Text("Tirer une carte")
                .font(Theme.Font.body(16, weight: .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        // tileInk : fond neonDeep plein, clair dans les 2 themes.
        .foregroundStyle(Theme.Color.onAccent)
        .background(Theme.Color.neonDeep)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.control))
    }

    private func setupIfNeeded() {
        guard engine == nil else { return }
        let players = appState.activePlayers.isEmpty ? appState.playerNames.map { Player(name: $0) } : appState.activePlayers
        engine = BorderlandEngine(players: players)
    }

    private func drawCard() {
        guard let engine else { return }
        let drawnCard = engine.drawCard()
        let loser = engine.currentPlayer
        currentCard = drawnCard
        if let drawnCard {
            lastPenalty = engine.resolvePenalty(for: drawnCard, loser: loser)
        }
        drawCount += 1
    }
}
