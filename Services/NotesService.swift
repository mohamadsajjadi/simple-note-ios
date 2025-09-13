import Foundation
import Combine

final class NotesService {
    static let shared = NotesService()
    private let api = APIService.shared

    // GET /api/notes/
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
        // اگر APIEndpoint.updateNote پارامتر را String می‌گیرد:
        return api.request(.updateNote(String(id), body), responseType: NoteDTO.self)
    }

    // DELETE /api/notes/{id}/
    func deleteNote(id: Int) -> AnyPublisher<BaseResponse, Error> {
        // اگر سرور 204 بدهد، APIService برای BaseResponse بدنه خالی را هندل می‌کند
        return api.request(.deleteNote(String(id)), responseType: BaseResponse.self)
    }
}
