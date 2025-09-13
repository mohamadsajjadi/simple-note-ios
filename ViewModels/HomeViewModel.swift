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
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let err) = completion {
                    self?.networkResult = .error(err.localizedDescription)
                }
            } receiveValue: { [weak self] items in
                self?.notes = items
                self?.networkResult = .success(items)
            }
            .store(in: &cancellables)
    }

    func refreshNotes() { loadNotes() }

    func delete(note: NoteDTO) {
        let backup = notes
        notes.removeAll { $0.id == note.id }
        NotesService.shared.deleteNote(id: note.id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure = completion { self?.notes = backup }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }
}
