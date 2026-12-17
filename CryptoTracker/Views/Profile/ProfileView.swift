import SwiftUI
import PhotosUI
import UIKit

struct ProfileView: View {

    @StateObject private var viewModel = ProfileViewModel()

    @EnvironmentObject private var watchlistViewModel: WatchlistViewModel

    @State private var selectedPhoto: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            Form {

                // MARK: - Avatar

                Section {
                    VStack(spacing: 16) {

                        if let data = viewModel.avatarData,
                           let image = UIImage(data: data) {

                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 110, height: 110)
                                .clipShape(Circle())

                        } else {

                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 110, height: 110)
                                .foregroundStyle(.secondary)
                        }

                        PhotosPicker(
                            selection: $selectedPhoto,
                            matching: .images
                        ) {
                            Text("Change Photo")
                                .fontWeight(.medium)
                        }

                        if viewModel.avatarData != nil {
                            Button("Remove Photo", role: .destructive) {
                                viewModel.removeAvatar()
                                selectedPhoto = nil
                            }
                            .font(.caption)
                        }

                        Text(
                            viewModel.name.isEmpty
                            ? "Crypto Investor"
                            : viewModel.name
                        )
                        .font(.title2)
                        .fontWeight(.bold)

                        if !viewModel.email.isEmpty {
                            Text(viewModel.email)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                }

                // MARK: - Personal Information

                Section("Personal Information") {

                    HStack {
                        Image(systemName: "person")
                            .foregroundStyle(.secondary)

                        TextField("Name", text: $viewModel.name)
                            .textContentType(.name)
                    }

                    HStack {
                        Image(systemName: "envelope")
                            .foregroundStyle(.secondary)

                        TextField("Email", text: $viewModel.email)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                }

                // MARK: - Statistics

                Section("Statistics") {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)

                        Text("Saved Cryptocurrencies")

                        Spacer()

                        Text("\(watchlistViewModel.favoriteCoinIDs.count)")
                            .fontWeight(.semibold)
                    }
                }

                // MARK: - About

                Section("About") {
                    HStack {
                        Text("Application")
                        Spacer()
                        Text("CryptoTracker")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0")
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Data Provider")
                        Spacer()
                        Text("CoinGecko")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Profile")
            .task(id: selectedPhoto) {
                guard let photo = selectedPhoto else {
                    return
                }

                do {
                    if let data = try await photo.loadTransferable(
                        type: Data.self
                    ), !Task.isCancelled {
                        viewModel.updateAvatar(data)
                    }
                } catch {
                    print("Unable to load photo: \(error)")
                }
            }
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(WatchlistViewModel())
}

