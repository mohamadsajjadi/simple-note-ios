import Foundation

// مطابق پاسخ سرور: id = Int
struct NoteDTO: Codable, Identifiable {
    let id: Int
    let title: String
    let description: String
    let created_at: String
    let updated_at: String
    // فیلدهای اضافی اگر باشند، نیازی نیست حتماً اینجا تعریف شوند
    // let creator_name: String?
    // let creator_username: String?
}

// نمایش تاریخ ساده
extension NoteDTO {
    var formattedDate: String { String(created_at.prefix(10)) } // YYYY-MM-DD
}

// درخواست‌ها (با description بجای content)
struct NoteCreateRequest: Codable {
    let title: String
    let description: String
}

struct NoteUpdateRequest: Codable {
    let title: String?
    let description: String?
}

/// ظرفِ انعطاف‌پذیر برای دیکد کردن هم آرایهٔ خالی/ساده و هم پاسخ صفحه‌بندی‌شده { results: [...] }
struct NotesEnvelope: Decodable {
    let items: [NoteDTO]

    private struct Paged: Decodable {
        let results: [NoteDTO]
    }

    init(from decoder: Decoder) throws {
        // 1) تلاش برای دیکد کردن آرایهٔ مستقیم
        if let arr = try? [NoteDTO](from: decoder) {
            self.items = arr
            return
        }
        // 2) تلاش برای دیکد کردن آبجکتِ صفحه‌بندی
        if let paged = try? Paged(from: decoder) {
            self.items = paged.results
            return
        }
        // 3) اگر هیچ‌کدام نشد، خطا بدهیم تا در لاگ ببینیم
        throw DecodingError.typeMismatch(
            NotesEnvelope.self,
            .init(codingPath: decoder.codingPath,
                  debugDescription: "Expected [NoteDTO] or {results:[NoteDTO]}")
        )
    }
}
