# Build an isolated simulator app against the engine's real ObjC bridge.
require 'xcodeproj'
require 'json'
Dir.chdir(__dir__)
bridge = File.expand_path(ENV.fetch('JASPER_APPLE_BRIDGE'))
settings = JSON.parse(File.read('../../settings.json'))
spec = settings['ios.swift_packages'].first
kit = ENV['JASPER_RC_STOREKIT'] == '1'
project = Xcodeproj::Project.new('Smoke.xcodeproj')
target = project.new_target(:application, 'Smoke', :ios, settings['ios.deployment_target'])
target.build_configurations.each do |config|
  config.build_settings['SWIFT_ACTIVE_COMPILATION_CONDITIONS'] = '$(inherited) DEBUG' if config.name == 'Debug'
  if kit
    config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] = ['$(inherited)', 'JASPER_RC_STOREKIT=1']
  end
  config.build_settings.merge!({
    'PRODUCT_BUNDLE_IDENTIFIER' => 'dev.jasper.rcsmoke',
    'SWIFT_OBJC_BRIDGING_HEADER' => File.expand_path('Bridge.h'),
    'HEADER_SEARCH_PATHS' => ['$(inherited)', bridge],
    'SWIFT_VERSION' => '5.0',
    'GENERATE_INFOPLIST_FILE' => 'YES',
    'CODE_SIGNING_ALLOWED' => 'NO',
    'TARGETED_DEVICE_FAMILY' => '1,2',
    'CLANG_ENABLE_OBJC_ARC' => 'YES'
  })
end
files = Dir['../../plugins/native/RevenueCat/ios/*.swift'] + ['../game/transport/ios/JasperRCFixture.m', File.join(bridge, 'JasperNative.m')]
files += kit ? ['StoreKitHost.m'] : ['Approval.swift', 'main.m']
files.each { |file| target.source_build_phase.add_file_reference(project.main_group.new_file(File.expand_path(file))) }
package = project.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
package.repositoryURL = spec['url']
package.requirement = {'kind' => 'exactVersion', 'version' => spec['version']}
project.root_object.package_references << package
spec['products'].each do |name|
  product = project.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  product.package = package
  product.product_name = name
  target.package_product_dependencies << product
  reference = project.new(Xcodeproj::Project::Object::PBXBuildFile)
  reference.product_ref = product
  target.frameworks_build_phase.files << reference
end
(Dir["../fixtures/*.json"] + ["build/offline/remote-config.txt"]).each do |file|
  target.resources_build_phase.add_file_reference(project.main_group.new_file(File.expand_path(file)))
end
ui = kit ? project.new_target(:unit_test_bundle, 'StoreKitTests', :ios, '15.0') :
           project.new_target(:ui_test_bundle, 'OfflineUITests', :ios, '15.0')
ui.add_dependency(target)
test_file = kit ? 'StoreKitTests.m' : 'OfflineUITests.swift'
ui.source_build_phase.add_file_reference(project.main_group.new_file(File.expand_path(test_file)))
if kit
  ui.resources_build_phase.add_file_reference(project.main_group.new_file(File.expand_path('Offline.storekit')))
end
ui.build_configurations.each do |config|
  config.build_settings.merge!({
    'PRODUCT_BUNDLE_IDENTIFIER' => 'dev.jasper.rcsmoke.ui',
    'TEST_TARGET_NAME' => 'Smoke',
    'SWIFT_VERSION' => '5.0',
    'GENERATE_INFOPLIST_FILE' => 'YES'
  })
  if kit
    config.build_settings.merge!({
      'CLANG_ENABLE_MODULES' => 'YES',
      'CLANG_ENABLE_OBJC_ARC' => 'YES',
      'TEST_HOST' => '$(BUILT_PRODUCTS_DIR)/Smoke.app/Smoke',
      'BUNDLE_LOADER' => '$(TEST_HOST)',
      'FRAMEWORK_SEARCH_PATHS' => ['$(inherited)', '$(SDKROOT)/Developer/Library/Frameworks']
    })
  end
end
project.save
scheme = Xcodeproj::XCScheme.new
scheme.configure_with_targets(target, ui, launch_target: true)
scheme.save_as(project.path, 'Smoke', true)
