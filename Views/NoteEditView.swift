import SwiftUI
import Combine

struct NoteEditView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var homeViewModel: HomeViewModel  // تا بعد حذف، لیست را تازه کنیم (اختیاری)
    @StateObject private var vm: NoteEditViewModel
    @State private var showDeleteConfirm = false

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
                    Text(err)
                        .foregroundColor(.red)
                        .font(.caption)
                }

                if vm.isEditing {
                    Section {
                        Button(role: .destructive) {
                            showDeleteConfirm = true
                        } label: {
                            HStack {
                                Image(systemName: "trash")
                                Text(vm.isDeleting ? "Deleting…" : "Delete Note")
                            }
                        }
                        .disabled(vm.isDeleting)
                    }
                }
            }
            .navigationTitle(vm.isEditing ? "Edit Note" : "New Note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(vm.isSaving ? "Saving…" : "Save") {
                        vm.save { ok in
                            if ok {
                                // بعد از ساخت/ادیت برگرد و لیست را تازه کن
                                dismiss()
                                homeViewModel.refreshNotes()
                            }
                        }
                    }
                    .disabled(vm.isSaving || vm.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .confirmationDialog(
                "Delete this note?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    vm.delete { ok in
                        if ok {
                            dismiss()
                            homeViewModel.refreshNotes()
                        }
                    }
                }
                Button("Cancel", role: .cancel) { }
            }
        }
    }
}

#Preview {
    // برای پیش‌نمایش بدون EnvironmentObject واقعی:
    NoteEditView().environmentObject(HomeViewModel())
}
