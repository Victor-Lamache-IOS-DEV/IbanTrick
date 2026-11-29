import SwiftUI

/// Original virtual debit card visual. Masked number only; no network marks.
struct LumenCardView: View {
    let holder: String
    var frozen: Bool = false

    var body: some View {
        ZStack {
            LumenCardBackground()
            LumenCardFace(holder: holder)
            if frozen {
                LumenCardFrost()
            }
        }
        .aspectRatio(1.586, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(frozen ? "Lumen card ending 4821, frozen" : "Lumen card ending 4821")
    }
}

private struct LumenCardBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Theme.accentDeep, Color(red: 0.03, green: 0.11, blue: 0.13), Theme.background],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            RadialGradient(
                colors: [Theme.accent.opacity(0.35), Color.clear],
                center: .topLeading,
                startRadius: 0,
                endRadius: 240
            )
            ConcentricRings(count: 7, anchor: .bottomTrailing)
                .stroke(Theme.accent.opacity(0.12), lineWidth: 1)
        }
    }
}

private struct LumenCardFace: View {
    let holder: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                Text("Lumen")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(Theme.textPrimary)
                Text("DEBIT")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Theme.accent)
                Spacer()
                Image(systemName: "wave.3.right")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 8)
            CardChip()
            Spacer(minLength: 8)
            Text("•••• 4821")
                .font(Theme.mono(.headline, weight: .semibold))
                .foregroundStyle(Theme.textPrimary)
            HStack(alignment: .bottom) {
                Text(holder.uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                VStack(alignment: .leading, spacing: 0) {
                    Text("EXP")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(Theme.textTertiary)
                    Text("09/29")
                        .font(Theme.mono(.caption, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                }
                LumenLogo(size: 26)
                    .padding(.leading, 6)
            }
            .padding(.top, 6)
        }
        .padding(18)
    }
}

/// Contact chip drawn from shapes.
private struct CardChip: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.86, green: 0.80, blue: 0.62), Color(red: 0.62, green: 0.56, blue: 0.42)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            VStack(spacing: 7) {
                Rectangle().fill(Color.black.opacity(0.22)).frame(height: 1)
                Rectangle().fill(Color.black.opacity(0.22)).frame(height: 1)
            }
            .padding(.horizontal, 3)
            Rectangle()
                .fill(Color.black.opacity(0.22))
                .frame(width: 1)
                .padding(.vertical, 3)
        }
        .frame(width: 40, height: 30)
    }
}

private struct LumenCardFrost: View {
    var body: some View {
        ZStack {
            Rectangle().fill(.ultraThinMaterial)
            Color.white.opacity(0.08)
            VStack(spacing: 6) {
                Image(systemName: "snowflake")
                    .font(.largeTitle.weight(.semibold))
                Text("Card frozen")
                    .font(.headline)
            }
            .foregroundStyle(Theme.textPrimary)
        }
    }
}
