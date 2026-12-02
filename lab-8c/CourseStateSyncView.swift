import Combine
import SwiftUI

struct CatalogCourse: Identifiable, Hashable {
    let id: String
    let title: String
    let instructor: String
}

/// Shared observable model owning course catalog and persisted favourites.
final class CourseFavoritesStore: ObservableObject {
    @Published private(set) var courses: [CatalogCourse] = [
        CatalogCourse(id: "IOS-101", title: "Swift Language", instructor: "Prof. Nair"),
        CatalogCourse(id: "IOS-102", title: "UIKit Layouts", instructor: "Prof. Rao"),
        CatalogCourse(id: "IOS-103", title: "SwiftUI State", instructor: "Prof. Sen")
    ]
    @Published private(set) var favoriteIDs: Set<String>

    private let defaults: UserDefaults
    private let storageKey = "lab8c.favoriteCourseIDs"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let saved = defaults.stringArray(forKey: storageKey) ?? []
        self.favoriteIDs = Set(saved)
    }

    func isFavorite(_ courseID: String) -> Bool {
        favoriteIDs.contains(courseID)
    }

    func setFavorite(_ isFav: Bool, for courseID: String) {
        if isFav {
            favoriteIDs.insert(courseID)
        } else {
            favoriteIDs.remove(courseID)
        }
        // Extension: Persist favourites locally across launches.
        defaults.set(Array(favoriteIDs), forKey: storageKey)
    }

    func bindingForFavorite(courseID: String) -> Binding<Bool> {
        Binding(
            get: { self.isFavorite(courseID) },
            set: { self.setFavorite($0, for: courseID) }
        )
    }
}

/// Child view editing parent/shared state through a `@Binding<Bool>`.
struct FavoriteHeartButton: View {
    @Binding var isFavorite: Bool

    var body: some View {
        Button {
            isFavorite.toggle()
        } label: {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(isFavorite ? .red : .secondary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isFavorite ? "Remove from favourites" : "Add to favourites")
    }
}

struct CourseStateListView: View {
    @StateObject private var store = CourseFavoritesStore()
    // Local view state: only this screen cares about the search text & filter toggle.
    @State private var searchText: String = ""
    @State private var showFavoritesOnly: Bool = false

    private var visibleCourses: [CatalogCourse] {
        store.courses.filter { course in
            let matchesFav = !showFavoritesOnly || store.isFavorite(course.id)
            let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = trimmed.isEmpty || course.title.localizedCaseInsensitiveContains(trimmed)
            return matchesFav && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Toggle("Favourites Only", isOn: $showFavoritesOnly)

                ForEach(visibleCourses) { course in
                    HStack {
                        NavigationLink {
                            CourseStateDetailView(
                                course: course,
                                isFavorite: store.bindingForFavorite(courseID: course.id)
                            )
                        } label: {
                            VStack(alignment: .leading) {
                                Text(course.title).font(.headline)
                                Text(course.instructor).font(.caption).foregroundStyle(.secondary)
                            }
                        }

                        Spacer()
                        FavoriteHeartButton(isFavorite: store.bindingForFavorite(courseID: course.id))
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search courses")
            .navigationTitle("Courses (\(store.favoriteIDs.count) ★)")
        }
    }
}

struct CourseStateDetailView: View {
    let course: CatalogCourse
    @Binding var isFavorite: Bool
    @State private var showLocalNotesTip: Bool = false

    var body: some View {
        Form {
            Section("Course") {
                LabeledContent("Code", value: course.id)
                LabeledContent("Title", value: course.title)
                LabeledContent("Instructor", value: course.instructor)
            }

            Section("Status") {
                HStack {
                    Text("Favourite")
                    Spacer()
                    FavoriteHeartButton(isFavorite: $isFavorite)
                }
            }

            Section {
                Toggle("Show Study Tip (Local State)", isOn: $showLocalNotesTip)
                if showLocalNotesTip {
                    Text("Changes to Favourite sync back to the list and persist in UserDefaults.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(course.title)
    }
}
