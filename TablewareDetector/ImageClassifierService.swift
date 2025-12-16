//
//  ImageClassifierService.swift
//  TablewareDetector
//
//  Created by Софья Тащян on 19.11.2025.
//

import Foundation
import Vision
import CoreML
import UIKit

class ImageClassifierService: ObservableObject {
    @Published var result: String = "Результат анализа"
    @Published var confidence: Double = 0.0
    @Published var isAnalyzing: Bool = false
    
    func classifyImage(_ image: UIImage) {
        isAnalyzing = true
        result = "Анализируем изображение..."
        confidence = 0.0
        
        guard let ciImage = CIImage(image: image) else {
            result = "Ошибка обработки изображения"
            isAnalyzing = false
            return
        }
        
        guard let model = try? VNCoreMLModel(for: ForkSpoonClassifier(configuration: MLModelConfiguration()).model) else {
            result = "Ошибка загрузки модели"
            isAnalyzing = false
            return
        }
        
        let request = VNCoreMLRequest(model: model) { [weak self] request, error in
            DispatchQueue.main.async {
                self?.isAnalyzing = false
                
                if error != nil {
                    self?.result = "Ошибка анализа"
                    return
                }
                
                if let results = request.results as? [VNClassificationObservation],
                   let topResult = results.first {
                    let identifier = topResult.identifier
                    self?.confidence = Double(topResult.confidence)
                    
                    switch identifier {
                    case "fork":
                        self?.result = "🍴 Вилка"
                    case "spoon":
                        self?.result = "🥄 Ложка"
                    default:
                        self?.result = "📸 \(identifier.capitalized)"
                    }
                } else {
                    self?.result = "Не удалось распознать"
                }
            }
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try VNImageRequestHandler(ciImage: ciImage).perform([request])
            } catch {
                DispatchQueue.main.async {
                    self.isAnalyzing = false
                    self.result = "Ошибка обработки"
                }
            }
        }
    }
}
