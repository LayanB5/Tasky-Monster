import SwiftUI

struct SplashView: View {
    var onFinish: () -> Void
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [
                Color(red: 0.88, green: 0.94, blue: 0.90),
                Color(red: 0.69, green: 0.80, blue: 0.75)
            ]), startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            
            VStack {
                Spacer()
                Text("Monster Task")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.black)
                
                Image("bm")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 300)
                    .padding(.top, 280)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                onFinish()
            }
        }
    }
}

#Preview {
    SplashView(onFinish: {})
}

