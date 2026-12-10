import SwiftUI

struct FilterBarView: View {
    @ObservedObject var viewModel: LibraryViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(label: "收藏", systemImage: "heart.fill", isSelected: viewModel.showFavoritesOnly) {
                    viewModel.showFavoritesOnly.toggle()
                }

                Divider().frame(height: 20)

                ForEach(Score.Difficulty.allCases, id: \.self) { difficulty in
                    FilterChip(label: difficulty.rawValue, isSelected: viewModel.selectedDifficulty == difficulty) {
                        viewModel.selectedDifficulty = viewModel.selectedDifficulty == difficulty ? nil : difficulty
                    }
                }

                Divider().frame(height: 20)

                ForEach(Score.Genre.allCases, id: \.self) { genre in
                    FilterChip(label: genre.rawValue, isSelected: viewModel.selectedGenre == genre) {
                        viewModel.selectedGenre = viewModel.selectedGenre == genre ? nil : genre
                    }
                }
            }
            .padding(.horizontal, 4)
        }
    }
}

private struct FilterChip: View {
    let label: String
    var systemImage: String? = nil
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let image = systemImage {
                    Image(systemName: image).font(.caption)
                }
                Text(label).font(.subheadline)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.accentColor : Color(.systemGray5))
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    FilterBarView(viewModel: LibraryViewModel())
        .padding()
}
