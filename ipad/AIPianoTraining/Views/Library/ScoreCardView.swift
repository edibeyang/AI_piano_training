import SwiftUI

struct ScoreCardView: View {
    let score: Score
    let onFavoriteTapped: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(score.title)
                    .font(.headline)
                Text(score.composer)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    DifficultyBadge(difficulty: score.difficulty)
                    GenreBadge(genre: score.genre)
                }
                .padding(.top, 2)
            }

            Spacer()

            Button(action: onFavoriteTapped) {
                Image(systemName: score.isFavorited ? "heart.fill" : "heart")
                    .foregroundStyle(score.isFavorited ? Color.red : Color.secondary)
                    .font(.title3)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Badges

private struct DifficultyBadge: View {
    let difficulty: Score.Difficulty

    var color: Color {
        switch difficulty {
        case .beginner:    return .green
        case .elementary:  return .mint
        case .intermediate: return .blue
        case .advanced:    return .orange
        case .expert:      return .red
        }
    }

    var body: some View {
        Text(difficulty.rawValue)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

private struct GenreBadge: View {
    let genre: Score.Genre

    var body: some View {
        Text(genre.rawValue)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(Color(.systemGray5))
            .foregroundStyle(Color.secondary)
            .clipShape(Capsule())
    }
}

#Preview {
    ScoreCardView(score: Score.samples[0]) {}
        .padding()
}
