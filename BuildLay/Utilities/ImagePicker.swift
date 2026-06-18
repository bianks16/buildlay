//
//  ImagePicker.swift
//  BuildLay
//
//  UIImagePickerController wrapper (iOS 14-safe) + on-disk image store.
//

import SwiftUI
import UIKit

enum ImageStore {
    private static var dir: URL {
        let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("BuildLayPhotos")
        if !FileManager.default.fileExists(atPath: d.path) {
            try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
        }
        return d
    }

    /// Save an image, returning its filename.
    static func save(_ image: UIImage) -> String? {
        let name = UUID().uuidString + ".jpg"
        guard let data = image.jpegData(compressionQuality: 0.7) else { return nil }
        let url = dir.appendingPathComponent(name)
        try? data.write(to: url, options: .atomic)
        return name
    }

    static func load(_ name: String?) -> UIImage? {
        guard let name = name else { return nil }
        let url = dir.appendingPathComponent(name)
        return UIImage(contentsOfFile: url.path)
    }

    static func delete(_ name: String?) {
        guard let name = name else { return }
        try? FileManager.default.removeItem(at: dir.appendingPathComponent(name))
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    var sourceType: UIImagePickerController.SourceType = .photoLibrary
    let onPicked: (UIImage) -> Void
    @Environment(\.presentationMode) private var presentation

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        if UIImagePickerController.isSourceTypeAvailable(sourceType) {
            picker.sourceType = sourceType
        }
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.onPicked(image)
            }
            parent.presentation.wrappedValue.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentation.wrappedValue.dismiss()
        }
    }
}

/// Displays a stored image by filename, with a placeholder fallback.
struct StoredImageView: View {
    let name: String?
    var height: CGFloat = 120

    var body: some View {
        Group {
            if let img = ImageStore.load(name) {
                Image(uiImage: img).resizable().scaledToFill()
            } else {
                ZStack {
                    Rectangle().fill(AppColors.bgDepth)
                    Image(systemName: "photo").foregroundColor(AppColors.textMuted)
                }
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .clipped()
        .cornerRadius(12)
    }
}
