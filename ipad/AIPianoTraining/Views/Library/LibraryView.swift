import SwiftUI

struct LibraryView: View {
    @ObservedObject var viewModel: LibraryViewModel
    @Binding var selectedScore: Score?
    @ObservedObject var midiInput: MIDIInputManager
    @State private var isImporting = false

    var body: some View {
        List(selection: $selectedScore) {
            FilterBarView(viewModel: viewModel)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .padding(.vertical, 4)

            if viewModel.filteredScores.isEmpty {
                ContentUnavailableView.search(text: viewModel.searchText)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            } else {
                ForEach(viewModel.filteredScores) { score in
                    ScoreCardView(score: score) {
                        viewModel.toggleFavorite(score)
                    }
                    .tag(score)
                }
            }

            KeyboardStatusView(midiInput: midiInput)
        }
        .listStyle(.insetGrouped)
        .searchable(text: $viewModel.searchText, prompt: "搜索曲目或作曲家")
        .navigationTitle("曲库")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { isImporting = true } label: {
                    Label("导入乐谱", systemImage: "square.and.arrow.down")
                }
            }
            if viewModel.hasActiveFilters {
                ToolbarItem(placement: .topBarLeading) {
                    Button("清除筛选") { viewModel.clearFilters() }
                        .tint(.secondary)
                }
            }
        }
        .fileImporter(
            isPresented: $isImporting,
            allowedContentTypes: ScoreImporter.supportedTypes,
            allowsMultipleSelection: false
        ) { result in
            if case .success(let urls) = result, let url = urls.first {
                viewModel.importScore(from: url)
            }
        }
        .alert("导入失败", isPresented: .init(
            get: { viewModel.importError != nil },
            set: { if !$0 { viewModel.importError = nil } }
        )) {
            Button("确定", role: .cancel) { viewModel.importError = nil }
        } message: {
            Text(viewModel.importError?.errorDescription ?? "")
        }
    }
}

#Preview {
    NavigationSplitView {
        LibraryView(
            viewModel: LibraryViewModel(),
            selectedScore: .constant(nil),
            midiInput: MIDIInputManager()
        )
    } detail: {
        Text("选择曲目")
    }
}
