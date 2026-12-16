Pod::Spec.new do |s|
  s.name = 'MKSwitch'
  s.version = '1.0.0'
  s.summary = '支持图片、颜色、拖动与触觉反馈的 UIKit 开关。'
  s.homepage = 'https://github.com/Fushanshui-j/MKSwitch'
  s.author = 'Fushanshui'
  s.license = { :type => 'Proprietary', :file => 'LICENSE' }
  s.source = { :git => 'https://github.com/Fushanshui-j/MKSwitch.git', :tag => s.version.to_s }
  s.ios.deployment_target = '16.0'
  s.swift_version = '6.0'
  s.source_files = 'Sources/MKSwitch/**/*.swift'
end
