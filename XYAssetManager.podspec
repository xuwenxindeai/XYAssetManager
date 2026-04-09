Pod::Spec.new do |s|
  s.name         = "XYAssetManager"
  s.version      = "2.6.0"
  s.summary      = "Asset Manager Library for iOS"
  s.description  = <<-DESC
                   A library for managing assets in iOS applications.
                   DESC
  s.homepage     = "https://github.com/xuwenxindeai/XYAssetManager"
  s.license      = "MIT"
  s.author       = { "xuwenxin" => "xuwenxin@example.com" }
  s.platform     = :ios, "9.0"
  s.source       = { :git => "https://github.com/xuwenxindeai/XYAssetManager.git", :tag => "#{s.version}" }
  s.source_files = "*.{h,m}"
  s.requires_arc = true
end
