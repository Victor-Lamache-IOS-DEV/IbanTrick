import SwiftUI

/// Section title with an optional trailing accessory (e.g. a "See all" link).
struct SectionHeader<Accessory: View>: View {
    let title: String
    let accessory: Accessory

    init(_ title: String, @ViewBuilder accessory: () -> Accessory) {
        self.title = title
        self.accessory = accessory()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.textPrimary)
            Spacer()
            accessory
        }
    }
}

extension SectionHeader where Accessory == EmptyView {
    init(_ title: String) {
        self.init(title) { EmptyView() }
    }
}

/// Small tinted capsule label.
struct Pill: View {
    let text: String
    var symbol: String? = nil
    var tint: Color = Theme.accent

    var body: some View {
        HStack(spacing: 4) {
            if let symbol {
                Image(systemName: symbol)
            }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(tint.opacity(0.16), in: Capsule())
    }
}

/// Selectable capsule used for filters and month selectors.
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(isSelected ? Theme.background : Theme.textPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Theme.accent : Theme.cardElevated, in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Circular progress ring.
struct ProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 6
    var tint: Color = Theme.accent

    private var clamped: CGFloat {
        CGFloat(min(max(progress, 0), 1))
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.18), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

/// Category symbol in a tinted circle.
struct CategoryIcon: View {
    let category: TxCategory
    var size: CGFloat = 42

    var body: some View {
        Image(systemName: category.symbol)
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(category.tint)
            .frame(width: size, height: size)
            .background(category.tint.opacity(0.16), in: Circle())
            .accessibilityHidden(true)
    }
}

/// Initials in a tinted circle.
struct InitialsAvatar: View {
    let name: String
    var size: CGFloat = 44
    var tint: Color = Theme.accent

    static func initials(_ name: String) -> String {
        let parts = name.split(separator: " ").prefix(2)
        let letters: [String] = parts.compactMap { $0.first }.map { String($0) }
        let joined = letters.joined()
        return joined.isEmpty ? "L" : joined.uppercased()
    }

    var body: some View {
        Text(Self.initials(name))
            .font(.system(size: size * 0.38, weight: .semibold, design: .rounded))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.16), in: Circle())
            .overlay(Circle().strokeBorder(tint.opacity(0.35), lineWidth: 1))
            .accessibilityHidden(true)
    }
}

/// Label / value line used on detail screens.
struct InfoRow: View {
    let label: String
    let value: String
    var mono: Bool = false

    private var valueFont: Font {
        if mono {
            return Theme.mono(.subheadline, weight: .semibold)
        }
        return Font.subheadline.weight(.semibold)
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            Spacer(minLength: 12)
            Text(value)
                .font(valueFont)
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}

/// One inert menu entry.
struct MenuItem: Identifiable {
    let title: String
    let symbol: String
    var subtitle: String? = nil
    var id: String { title }
}

/// Grouped list of chevron rows; every tap goes to `onTap`.
struct MenuGroup: View {
    let items: [MenuItem]
    let onTap: (MenuItem) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(items) { item in
                Button {
                    onTap(item)
                } label: {
                    MenuRowLabel(item: item)
                }
                .buttonStyle(.plain)
                if item.id != items.last?.id {
                    Divider()
                        .overlay(Theme.separator)
                        .padding(.leading, 64)
                }
            }
        }
        .lumenSurface()
    }
}

struct MenuRowLabel: View {
    let item: MenuItem

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: item.symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 34, height: 34)
                .background(Theme.accent.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.body)
                    .foregroundStyle(Theme.textPrimary)
                if let subtitle = item.subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }
            Spacer(minLength: 8)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.textTertiary)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}
