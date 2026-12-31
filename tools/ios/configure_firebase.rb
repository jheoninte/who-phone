# Run against the generated Xcode project. The real configuration stays outside git.
require "fileutils"
require "open3"
begin
  require "xcodeproj"
rescue LoadError
  abort "Install xcodeproj 1.27.0 on the Mac first (gem install --user-install xcodeproj -v 1.27.0)."
end

project_path, config_path, bundle = ARGV
abort "Usage: configure_firebase.rb project.xcodeproj GoogleService-Info.plist bundle-id" unless bundle

def plist_value(path, key)
  value, status = Open3.capture2e("/usr/libexec/PlistBuddy", "-c", "Print #{key}", path)
  abort "Firebase config is missing #{key}." unless status.success? && !value.strip.empty?
  value.strip
end

abort "Firebase config belongs to a different iOS bundle." unless plist_value(config_path, "BUNDLE_ID") == bundle
plist_value(config_path, "GOOGLE_APP_ID")
plist_value(config_path, "PROJECT_ID")

project = Xcodeproj::Project.open(project_path)
target = project.targets.find { |candidate| candidate.product_type == "com.apple.product-type.application" }
abort "No application target in the Godot export." unless target

root = File.dirname(File.expand_path(project_path))
source_name = "SusininFirebaseAnalytics.m"
config_name = "GoogleService-Info.plist"
FileUtils.cp(File.join(__dir__, source_name), File.join(root, source_name))
FileUtils.cp(config_path, File.join(root, config_name))
source = project.main_group.find_file_by_path(source_name) || project.main_group.new_file(source_name)
config = project.main_group.find_file_by_path(config_name) || project.main_group.new_file(config_name)
target.add_file_references([source])
target.add_resources([config])

url = "https://github.com/firebase/firebase-ios-sdk.git"
package = project.root_object.package_references.find { |ref| ref.respond_to?(:repositoryURL) && ref.repositoryURL == url }
unless package
  package = project.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
  package.repositoryURL = url
  project.root_object.package_references << package
end
package.requirement = {"kind" => "exactVersion", "version" => "11.15.0"}
product = target.package_product_dependencies.find { |ref| ref.product_name == "FirebaseAnalyticsCore" }
unless product
  product = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  product.package = package
  product.product_name = "FirebaseAnalyticsCore"
  target.package_product_dependencies << product
  link = project.new(Xcodeproj::Project::Object::PBXBuildFile)
  link.product_ref = product
  target.frameworks_build_phase.files << link
end

target.build_configurations.each do |build|
  settings = build.build_settings
  settings["CLANG_ENABLE_MODULES"] = "YES"
end

info_file = target.build_configurations.map { |build| build.build_settings["INFOPLIST_FILE"] }.compact.uniq
abort "Cannot locate the app Info.plist." if info_file.empty?
info_file.each do |file|
  path = File.expand_path(file.sub(/\A\$\((?:SRCROOT|PROJECT_DIR)\)\//, ""), root)
  info = Xcodeproj::Plist.read_from_path(path)
  info["FIREBASE_ANALYTICS_COLLECTION_ENABLED"] = true
  info["GOOGLE_ANALYTICS_IDFV_COLLECTION_ENABLED"] = false
  info["GOOGLE_ANALYTICS_DEFAULT_ALLOW_AD_STORAGE"] = false
  info["GOOGLE_ANALYTICS_DEFAULT_ALLOW_AD_USER_DATA"] = false
  info["GOOGLE_ANALYTICS_DEFAULT_ALLOW_AD_PERSONALIZATION_SIGNALS"] = false
  Xcodeproj::Plist.write_to_path(info, path)
end

project.save
puts "Firebase Analytics Core configured for the Godot iOS target."
