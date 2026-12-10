import SwiftUI

struct ContentView: View {
    @StateObject private var libraryVM = LibraryViewModel()
    @State private var selectedScore: Score?

    var body: some View {
        NavigationSplitView {
            LibraryView(viewModel: libraryVM, selectedScore: $selectedScore)
        } detail: {
            ScorePanelView(score: selectedScore)
        }
        .navigationSplitViewStyle(.balanced)
    }
}

#Preview {
    ContentView()
}
