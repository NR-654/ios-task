import SwiftUI

// MARK: - Root App View

struct RootView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var notesViewModel = NotesViewModel()

    var body: some View {
        Group {
            if let user = authViewModel.currentUser {
                HomeView(user: user)
                    .environmentObject(authViewModel)
                    .environmentObject(notesViewModel)
            } else {
                AuthContainerView()
                    .environmentObject(authViewModel)
            }
        }
    }
}

// MARK: - Auth Container (Login / Signup tabs)

struct AuthContainerView: View {
    @State private var selection: Int = 0

    var body: some View {
        NavigationView {
            VStack {
                Picker("Mode", selection: $selection) {
                    Text("Login").tag(0)
                    Text("Sign Up").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()

                if selection == 0 {
                    LoginView()
                } else {
                    SignupView()
                }
            }
            .navigationTitle("Notes App")
        }
    }
}

// MARK: - Login View

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    @State private var identifier: String = ""
    @State private var password: String = ""

    var body: some View {
        Form {
            Section(header: Text("Login")) {
                TextField("Mobile or Email", text: $identifier)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                SecureField("Password", text: $password)
            }

            if let error = authViewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
            }

            Button(action: {
                authViewModel.login(identifier: identifier, password: password)
            }) {
                Text("Login")
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Signup View

struct SignupView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    @State private var name: String = ""
    @State private var mobile: String = ""
    @State private var email: String = ""
    @State private var password: String = ""

    var body: some View {
        Form {
            Section(header: Text("Personal Details")) {
                TextField("Name", text: $name)
                TextField("Mobile (Indian)", text: $mobile)
                    .keyboardType(.numberPad)
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                SecureField("Password", text: $password)
            }

            if let error = authViewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
            }

            Button(action: {
                authViewModel.signup(name: name, mobile: mobile, email: email, password: password)
            }) {
                Text("Sign Up")
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Home View (Notes List)

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var notesViewModel: NotesViewModel

    let user: User

    @State private var isPresentingAddNote = false

    var body: some View {
        NavigationView {
            List {
                ForEach(notesViewModel.notes) { note in
                    NavigationLink(destination: NoteDetailView(note: note)) {
                        HStack(alignment: .top, spacing: 12) {
                            if let image = notesViewModel.noteImages(note).first {
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 60, height: 60)
                                    .clipped()
                                    .cornerRadius(8)
                            } else {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(width: 60, height: 60)
                                    .cornerRadius(8)
                                    .overlay(
                                        Image(systemName: "photo")
                                            .foregroundColor(.gray)
                                    )
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(note.title)
                                    .font(.headline)
                                    .lineLimit(1)
                                Text(note.description)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle("Your Notes")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Logout") {
                        authViewModel.logout()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { isPresentingAddNote = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .onAppear {
                notesViewModel.loadNotes(for: user.id)
            }
            .sheet(isPresented: $isPresentingAddNote) {
                AddNoteView(user: user)
                    .environmentObject(notesViewModel)
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Note Detail View

struct NoteDetailView: View {
    @EnvironmentObject var notesViewModel: NotesViewModel

    let note: Note

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if !notesViewModel.noteImages(note).isEmpty {
                    TabView {
                        ForEach(Array(notesViewModel.noteImages(note).enumerated()), id: \.offset) { _, image in
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 260)
                    .tabViewStyle(PageTabViewStyle())
                }

                Text(note.title)
                    .font(.title)
                    .bold()

                Text(note.description)
                    .font(.body)
            }
            .padding()
        }
        .navigationTitle("Details")
    }
}

// MARK: - Add Note View

struct AddNoteView: View {
    @Environment(\.presentationMode) private var presentationMode
    @EnvironmentObject var notesViewModel: NotesViewModel

    let user: User

    @State private var title: String = ""
    @State private var description: String = ""
    @State private var images: [UIImage] = []

    @State private var isShowingImagePicker = false
    @State private var imageSource: UIImagePickerController.SourceType = .photoLibrary

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Note")) {
                    TextField("Title (5–100 chars)", text: $title)
                    TextEditor(text: $description)
                        .frame(minHeight: 120)
                }

                Section(header: Text("Photos (max 10)")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(Array(images.enumerated()), id: \.offset) { index, image in
                                Image(uiImage: image)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 80, height: 80)
                                    .clipped()
                                    .cornerRadius(8)
                            }
                        }
                    }

                    HStack {
                        Button("From Gallery") {
                            imageSource = .photoLibrary
                            isShowingImagePicker = true
                        }
                        Button("From Camera") {
                            imageSource = .camera
                            isShowingImagePicker = true
                        }
                        .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                    }
                }

                if let error = notesViewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                }
            }
            .navigationTitle("Add Note")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        notesViewModel.addNote(
                            for: user.id,
                            title: title,
                            description: description,
                            images: images
                        )
                        if notesViewModel.errorMessage == nil {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
            }
            .sheet(isPresented: $isShowingImagePicker) {
                ImagePicker(
                    sourceType: imageSource,
                    onImagePicked: { image in
                        if images.count < 10 {
                            images.append(image)
                        }
                    }
                )
            }
        }
    }
}

// MARK: - Previews (for Xcode)

struct RootView_Previews: PreviewProvider {
    static var previews: some View {
        RootView()
    }
}

