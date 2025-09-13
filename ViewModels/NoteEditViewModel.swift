import Foundation
import Combine

final class NoteEditViewModel: ObservableObject {
    @Published var title: String = ""
    @Published var descriptionText: String = ""   // بجای content
    @Published var isSaving: Bool = false
    @Published var error: String?

    private(set) var noteId: Int?  // ← Int
    private var cancellables = Set<AnyCancellable>()

    init(note: NoteDTO? = nil) {
        if let note = note {
            self.noteId = note.id
            self.title = note.title
            self.descriptionText = note.description
        }
    }

    var isEditing: Bool { noteId != nil }

    func save(completion: @escaping (Bool) -> Void) {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let d = descriptionText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { error = "Title cannot be empty"; completion(false); return }

        isSaving = true
        error = nil

        let publisher: AnyPublisher<NoteDTO, Error>
        if let id = noteId {
            publisher = NotesService.shared.updateNote(id: id, title: t, description: d)
        } else {
            publisher = NotesService.shared.createNote(title: t, description: d)
        }

        publisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] comp in
                self?.isSaving = false
                if case .failure(let e) = comp {
                    self?.error = e.localizedDescription
                    completion(false)
                }
            } receiveValue: { _ in
                completion(true)
            }
            .store(in: &cancellables)
    }
}
