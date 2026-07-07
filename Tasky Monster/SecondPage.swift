
import SwiftUI
import UIKit
import ImageIO

// 🟦 عرض GIF
struct MonsterGIFView: UIViewRepresentable {
    let gifName: String

    func makeUIView(context: Context) -> UIImageView {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.clipsToBounds = true
        imageView.loadGIF(named: gifName)
        return imageView
    }

    func updateUIView(_ uiView: UIImageView, context: Context) { }
}

extension UIImageView {
    func loadGIF(named name: String) {
        DispatchQueue.global().async {
            guard let path = Bundle.main.path(forResource: name, ofType: "gif"),
                  let data = NSData(contentsOfFile: path) else {
                print("⚠️ GIF \(name).gif not found")
                return
            }

            guard let source = CGImageSourceCreateWithData(data, nil) else { return }
            var images = [UIImage]()
            let count = CGImageSourceGetCount(source)

            for i in 0..<count {
                if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                    images.append(UIImage(cgImage: cgImage))
                }
            }

            DispatchQueue.main.async {
                self.animationImages = images
                self.animationDuration = Double(count) / 20.0
                self.startAnimating()
            }
        }
    }
}

// 🟩 الصفحة الرئيسية الأولى
struct SecondPage: View {
    @State private var monsterName: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.88, green: 0.94, blue: 0.90),
                        Color(red: 0.69, green: 0.80, blue: 0.75)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
                    Text("Welcome")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(Color(red: 0.18, green: 0.45, blue: 0.45))
                        .shadow(color: .black.opacity(0.25), radius: 6, x: 2, y: 4)
                        .padding(.top, 50)

                    Spacer()

                    TextField("Add a name to the monster", text: $monsterName)
                        .padding(14)
                        .background(Color.white.opacity(0.85))
                        .cornerRadius(14)
                        .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 4)
                        .padding(.horizontal, 36)

                    NavigationLink(
                        destination: ContentView(monsterName: monsterName)
                            .navigationBarBackButtonHidden(true)
                    ) {
                        Text("Save and Continue")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.teal, Color.blue]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                                .opacity(0.9)
                            )
                            .cornerRadius(14)
                            .padding(.horizontal, 36)
                    }
                    .disabled(monsterName.isEmpty)

                    Spacer()

                    MonsterGIFView(gifName: "a")
                        .frame(width: 120, height: 105)
                        .padding(Edge.Set.bottom, 40)   // ✅ إصلاح هنا
                }
            }
        }
    }
}

#Preview {
    SecondPage()
}
