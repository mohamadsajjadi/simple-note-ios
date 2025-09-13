import SwiftUI

struct HomeView: View {
    @EnvironmentObject var homeViewModel: HomeViewModel
    @State private var showingAddNote = false

    // رنگ‌های پس‌زمینه کارت‌ها
    private let noteColors: [Color] = [
        Color(red: 1.0, green: 0.98, blue: 0.77),
        Color(red: 1.0, green: 0.97, blue: 0.88),
        Color(red: 1.0, green: 0.99, blue: 0.91),
        Color(red: 1.0, green: 0.95, blue: 0.88),
        Color(red: 0.88, green: 0.96, blue: 1.0),
        Color(red: 0.91, green: 0.96, blue: 0.91),
        Color(red: 0.95, green: 0.90, blue: 0.96),
        Color(red: 1.0, green: 0.92, blue: 0.93)
    ]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {

                // Search Bar
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search...", text: $homeViewModel.searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal, 16)
                .padding(.top, 8)

                Group {
                    switch homeViewModel.networkResult {
                    case .idle, .loading:
                        ProgressView("Loading notes…")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)

                    case .success:
                        if homeViewModel.filteredNotes.isEmpty {
                            // Empty state
                            VStack(spacing: 16) {
                                Image(systemName: "note.text")
                                    .font(.system(size: 60))
                                    .foregroundColor(.gray)

                                Text("No notes yet")
                                    .font(.title2)
                                    .foregroundColor(.gray)

                                Text("Tap the button below to create your first note")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)

                                Button {
                                    showingAddNote = true
                                } label: {
                                    Label("Create a Note", systemImage: "plus.circle.fill")
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding()
                        } else {
                            ScrollView {
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                    ForEach(Array(homeViewModel.filteredNotes.enumerated()), id: \.element.id) { index, note in
                                        NavigationLink(destination: NoteEditView(note: note)) {
                                            NoteCard(
                                                note: note,
                                                backgroundColor: noteColors[index % noteColors.count]
                                            )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                            }
                            .refreshable {
                                homeViewModel.refreshNotes()
                            }
                        }

                    case .error(let message):
                        VStack(spacing: 16) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 60))
                                .foregroundColor(.red)

                            Text("Error")
                                .font(.title2)
                                .foregroundColor(.red)

                            Text(message)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)

                            Button("Retry") {
                                homeViewModel.refreshNotes()
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding()
                    }
                }
            }
            .navigationTitle("Notes")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showingAddNote = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
        // پس از ساخت نوت، لیست را تازه کن
        .sheet(isPresented: $showingAddNote, onDismiss: {
            homeViewModel.loadNotes()
        }) {
            NoteEditView(note: nil)
        }
        // بارگذاری اولیه امن (فقط بار اول)
        .task {
            if case .idle = homeViewModel.networkResult {
                homeViewModel.loadNotes()
            }
        }
    }
}

// کارت نمایشی با description
struct NoteCard: View {
    let note: NoteDTO
    let backgroundColor: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(note.title)
                .font(.headline)
                .fontWeight(.semibold)
                .lineLimit(2)
                .foregroundColor(.primary)

            Text(note.description)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(3)

            Spacer()

            Text(note.formattedDate)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 120)
        .background(backgroundColor)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    HomeView().environmentObject(HomeViewModel())
}
