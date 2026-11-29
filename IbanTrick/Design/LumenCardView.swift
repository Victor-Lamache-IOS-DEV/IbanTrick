import SwiftUI

/// Original virtual debit card visual: flat single tone. Masked number only; no network marks.
struct LumenCardView: View {
    let holder: String
    var frozen: Bool = false

    var body: some View {
        ZStack {
            Theme.accentDeep
            LumenCardFace(holder: holder)
            if frozen {
                LumenCardFrost()
            }
        }
        .aspectRatio(1.586, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                .strokeBorder(Theme.hairline, lineWidth: 1)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(frozen ? "Lumen card ending 4821, frozen" : "Lumen card ending 4821")
    }
}

private struct LumenCardFace: View {
    let holder: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Lumen")
                    .font(.headline.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
                Text("DEBIT")
                    .font(.caption2.weight(.medium))
                    .tracking(1.2)
                    .foregroundStyle(Theme.textSecondary)
                Spacer()
            }
            Spacer(minLength: 8)
            CardChip()
            Spacer(minLength: 8)
            Text("•••• 4821")
                .font(Theme.mono(.headline))
                .foregroundStyle(Theme.textPrimary)
            HStack(alignment: .bottom) {
                Text(holder.uppercased())
                    .font(.caption)
                    .tracking(0.6)
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                VStack(alignment: .leading, spacing: 0) {
                    Text("EXP")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundStyle(Theme.textTertiary)
                    Text("09/29")
                        .font(Theme.mono(.caption))
                        .foregroundStyle(Theme.textPrimary)
                }
                LumenLogo(size: 24)
                    .padding(.leading, 8)
            }
            .padding(.top, 6)
        }
        .padding(18)
    }
}

/// Minimal contact chip: a flat rounded rectangle with one hairline.
private struct CardChip: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(Color.white.opacity(0.16))
            Rectangle()
                .fill(Color.white.opacity(0.14))
                .frame(height: 1)
        }
        .frame(width: 34, height: 26)
    }
}

private struct LumenCardFrost: View {
    var body: some View {
        ZStack {
            Theme.background.opacity(0.72)
            VStack(spacing: 6) {
                Image(systemName: "snowflake")
                    .font(.title.weight(.light))
                Text("Card frozen")
                    .font(.subheadline.weight(.medium))
            }
            .foregroundStyle(Theme.textPrimary)
        }
    }
}
