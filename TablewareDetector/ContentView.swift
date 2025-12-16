//
//  ContentView.swift
//  TablewareDetector
//
//  Created by Софья Тащян on 18.11.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var classifier = ImageClassifierService()
    @State private var selectedImage: UIImage?
    @State private var showImagePicker = false
    @State private var imageSourceType: UIImagePickerController.SourceType = .photoLibrary
    
    var body: some View {
        VStack(spacing: 0) {
            Text("Анализатор столовых приборов")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.top, 90)
                .padding(.bottom, 10)
            
            Spacer()
            
            imageSection
            
            resultSection
            
            Spacer()
            
            buttonsSection
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage, sourceType: imageSourceType) { image in
                if let image = image {
                    classifier.classifyImage(image)
                }
            }
        }
        .onChange(of: selectedImage) { oldValue, newValue in
            if let image = newValue {
                classifier.classifyImage(image)
            }
        }
    }

    private var imageSection: some View {
        ZStack {
            Rectangle()
                .fill(Color.gray.opacity(0.1))
                .frame(height: 300)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.blue.opacity(0.3), lineWidth: 2)
                )
            
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 280)
                    .cornerRadius(12)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "fork.knife.circle")
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("Выберите изображение\nстолового прибора")
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .font(.subheadline)
                }
            }
            
            if classifier.isAnalyzing {
                ProgressView()
                    .scaleEffect(1.5)
                    .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                    .background(
                        Circle()
                            .fill(Color.white)
                            .frame(width: 80, height: 80)
                            .shadow(radius: 5)
                    )
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 30)
    }
    

    private var resultSection: some View {
        VStack(spacing: 8) {
            Text("\(classifier.result)")
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)
                .frame(height: 80)
            
            if classifier.confidence > 0 {
                HStack(spacing: 8) {
                    Text("Точность:")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Text("\(Int(classifier.confidence * 100))%")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(confidenceColor)
                    
                    Circle()
                        .fill(confidenceColor)
                        .frame(width: 12, height: 12)
                }
                .frame(height: 20)
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity)
        .frame(height: 80)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            classifier.confidence > 0 ?
                            confidenceColor.opacity(0.3) :
                            Color.gray.opacity(0.2),
                            lineWidth: 1
                        )
                )
        )
        .padding(.horizontal, 24)
        .padding(.bottom, 30)
    }
    
    private var buttonsSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                Button(action: { showImagePicker(with: .camera) }) {
                    HStack {
                        Image(systemName: "camera.fill")
                        Text("Камера")
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(14)
                    .shadow(color: .blue.opacity(0.3), radius: 4, y: 2)
                }
                .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
                
                Button(action: { showImagePicker(with: .photoLibrary) }) {
                    HStack {
                        Image(systemName: "photo.stack.fill")
                        Text("Галерея")
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(14)
                    .shadow(color: .green.opacity(0.3), radius: 4, y: 2)
                }
            }
            
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 30)
    }

    private var confidenceColor: Color {
        switch classifier.confidence {
        case 0.8...1.0: return .green
        case 0.6..<0.8: return .orange
        default: return .red
        }
    }
    
    private func showImagePicker(with sourceType: UIImagePickerController.SourceType) {
        self.imageSourceType = sourceType
        self.showImagePicker = true
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
