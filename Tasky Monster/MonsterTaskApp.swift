
import SwiftUI

@main
struct MonsterTaskApp: App {
    @State private var showSplash = true   // 👈 متغير للتحكم في عرض شاشة السبلاش

    var body: some Scene {
        WindowGroup {
            if showSplash {
                // 👇 شاشة البداية تظهر أولاً
                SplashView {
                    withAnimation {
                        showSplash = false   // ⏳ بعد 2 ثانية تختفي وتنتقل لصفحة الاسم
                    }
                }
            } else {
                SecondPage()   // 👈 صفحة إدخال اسم الوحش
            }
        }
    }
}

