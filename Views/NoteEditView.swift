import SwiftUI
import Combine

struct NoteEditView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm: NoteEditViewModel

    init(note: NoteDTO? = nil) {
        _vm = StateObject(wrappedValue: NoteEditViewModel(note: note))
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("TITLE")) {
                    TextField("Enter title", text: $vm.title)
                        .textInputAutocapitalization(.sentences)
                }

                Section(header: Text("DESCRIPTION")) {
                    TextEditor(text: $vm.descriptionText)
                        .frame(minHeight: 220)
                }

                if let err = vm.error {
                    Text(err).foregroundColor(.red).font(.caption)
                }
            }
            .navigationTitle(vm.isEditing ? "Edit Note" : "New Note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(vm.isSaving ? "Saving…" : "Save") {
                        vm.save { ok in if ok { dismiss() } }
                    }
                    .disabled(vm.isSaving || vm.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
