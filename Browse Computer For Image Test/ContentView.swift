//
//  ContentView.swift
//  Browse Compuer For Image Test
//
//  Created by Kurt on 24/9/2025.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContactImagePickerView: View {
    @State private var contactImageVariable: UIImage? = nil
    @State private var isShowingDocumentPicker = false
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                if let image = contactImageVariable {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "person.crop.circle.badge.plus")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.gray)
                        .padding(30)
                }
            }
            .frame(width: 160, height: 160)
            .clipShape(Circle())
            .overlay(Circle().strokeBorder(Color.gray, lineWidth: 2))
            .onTapGesture {
                print("Circle tapped → showing document picker")
                isShowingDocumentPicker = true
            }
            
            Text("Tap circle to choose an image")
                .foregroundStyle(.secondary)
        }
        .sheet(isPresented: $isShowingDocumentPicker) {
            DocumentPicker(image: $contactImageVariable)
        }
    }
}

/// UIKit bridge for Catalyst
struct DocumentPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    
    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(
            forOpeningContentTypes: [UTType.image],
            asCopy: true
        )
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker
        
        init(_ parent: DocumentPicker) {
            self.parent = parent
        }
        
        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard let url = urls.first else { return }
            print("Picked file: \(url)")
            
            do {
                let data = try Data(contentsOf: url)
                if let uiImage = UIImage(data: data) {
                    print("✅ Loaded image successfully")
                    parent.image = uiImage
                } else {
                    print("❌ Could not decode image")
                }
            } catch {
                print("❌ Error: \(error.localizedDescription)")
            }
        }
        
        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            print("Picker cancelled")
        }
    }
}

#Preview {
    ContactImagePickerView()
}
