Pod::Spec.new do |s|
  s.name = 'MKNavigationSwiftUI'
  s.version = '1.0.0'
  s.summary = '通过 UIHostingController 为 SwiftUI 页面提供 UIKit 导航和页面配置。'
  s.homepage = 'https://github.com/Fushanshui-j/MKNavigationSwiftUI'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKNavigationSwiftUI.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKNavigationSwiftUI/**/*.swift'
  s.dependency 'MKNavigation'
  s.dependency 'MKKeyboard'
end
