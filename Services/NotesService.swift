import Foundation
import Combine

final class NotesService {
    static let shared = NotesService()
    private let api = APIService.shared

    // GET /api/notes/
    // هر دو حالت پاسخ (آرایه یا صفحه‌بندی) را پشتیبانی می‌کنیم
    func listNotes() -> AnyPublisher<[NoteDTO], Error> {
        api.request(.getNotes, responseType: NotesEnvelope.self)
            .map(\.items)
            .eraseToAnyPublisher()
    }

    // POST /api/notes/
    func createNote(title: String, description: String) -> AnyPublisher<NoteDTO, Error> {
        let body = NoteCreateRequest(title: title, description: description)
        return api.request(.createNote(body), responseType: NoteDTO.self)
    }

    // PATCH /api/notes/{id}/
    func updateNote(id: Int, title: String, description: String) -> AnyPublisher<NoteDTO, Error> {
        let body = NoteUpdateRequest(title: title, description: description)
        // اگر APIEndpoint.updateNote پارامتر id را String می‌گیرد، تبدیل کن:
        return api.request(.updateNote(String(id), body), responseType: NoteDTO.self)
    }

    // DELETE /api/notes/{id}/
    func deleteNote(id: Int) -> AnyPublisher<BaseResponse, Error> {
        return api.request(.deleteNote(String(id)), responseType: BaseResponse.self)
    }
}
