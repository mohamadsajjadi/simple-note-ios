import Foundation
import Combine

final class HomeViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published private(set) var notes: [NoteDTO] = []
    @Published var networkResult: NetworkResult<[NoteDTO]> = .idle

    private var cancellables = Set<AnyCancellable>()

    var filteredNotes: [NoteDTO] {
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return notes }
        return notes.filter {
            $0.title.localizedCaseInsensitiveContains(q) ||
            $0.description.localizedCaseInsensitiveContains(q)
        }
    }

    func loadNotes() {
        networkResult = .loading

        NotesService.shared.listNotes()
            .handleEvents(receiveSubscription: { _ in
                print("📝 Fetch notes…")
            }, receiveOutput: { items in
                print("📝 Got \(items.count) notes")
            }, receiveCompletion: { comp in
                if case .failure(let err) = comp {
                    print("🛑 Notes error:", err.localizedDescription)
                }
            })
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.networkResult = .error(error.localizedDescription)
                }
            } receiveValue: { [weak self] items in
                self?.notes = items
                self?.networkResult = .success(items)  // ← موفق
            }
            .store(in: &cancellables)
    }

    func refreshNotes() { loadNotes() }
}
