import SwiftUI

struct ContentView: View {
    @StateObject private var libraryVM = LibraryViewModel()
    @StateObject private var midiInput = MIDIInputManager()
    @State private var selectedScore: Score?

    var body: some View {
        NavigationSplitView {
            LibraryView(
                viewModel: libraryVM,
                selectedScore: $selectedScore,
                midiInput: midiInput
            )
        } detail: {
            ScorePanelView(score: selectedScore)
        }
        .navigationSplitViewStyle(.balanced)
    }
}

#Preview {
    ContentView()
}
