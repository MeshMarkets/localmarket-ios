//
//  CreateListingView.swift
//  LocalMarket
//

import SwiftUI
import PhotosUI

struct CreateListingView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var description = ""
    @State private var category = "Electronics"
    @State private var condition = "Good"
    @State private var price = ""
    @State private var city = ""
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var isSubmitting = false
    @State private var success = false

    private let categories = ["Electronics", "Furniture", "Sports", "Clothing", "Books", "Other"]
    private let conditions = ["Like New", "Good", "Fair", "Used"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Photos") {
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        if let data = selectedImageData, let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 120)
                                .frame(maxWidth: .infinity)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        } else {
                            Label("Add photo", systemImage: "photo.badge.plus")
                                .frame(height: 80)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .onChange(of: selectedItem) { _, newValue in
                        Task {
                            selectedImageData = try? await newValue?.loadTransferable(type: Data.self)
                        }
                    }
                }
                Section("Details") {
                    TextField("Title", text: $title)
                    TextField("Description", text: $description, axis: .vertical)
                        .lineLimit(4...8)
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                    Picker("Condition", selection: $condition) {
                        ForEach(conditions, id: \.self) { Text($0) }
                    }
                    TextField("Price (USD)", text: $price)
                        .keyboardType(.decimalPad)
                    TextField("City (optional)", text: $city)
                }
            }
            .navigationTitle("New Listing")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") { Task { await submit() } }
                        .disabled(title.isEmpty || price.isEmpty || isSubmitting)
                }
            }
            .alert("Listing Created", isPresented: $success) {
                Button("OK") { dismiss() }
            } message: {
                Text("Your listing is now live.")
            }
        }
    }

    private func submit() async {
        isSubmitting = true
        defer { isSubmitting = false }
        // TODO: POST /media/presigned-upload, upload to Supabase, POST /listings, POST /listings/:id/photos
        try? await Task.sleep(nanoseconds: 800_000_000)
        success = true
    }
}
