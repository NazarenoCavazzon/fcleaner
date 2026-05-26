/// {@template macos_constants}
/// Constants used by the macOS cleaner implementation.
/// {@endtemplate}
class MacOSConstants {
  /// {@macro macos_constants}
  const MacOSConstants._();

  /// Patterns for files that should not be cleaned by default.
  static const defaultWhitelistPatterns = [
    '~/Library/Caches/ms-playwright*',
    '~/.cache/huggingface*',
    '~/.m2/repository/*',
    '~/.ollama/models/*',
  ];

  /// Age in days for files to be considered temporary.
  static const tempFileAgeDays = 7;

  /// Age in days for orphaned data to be considered safe to clean.
  static const orphanDataAgeDays = 60;

  /// Maximum number of parallel scanning jobs.
  static const maxParallelJobs = 15;

  /// Config directory for the app.
  static const configDirectory = '~/.config/fcleaner';

  /// Whitelist file name.
  static const whitelistFileName = 'whitelist';

  /// Category ID to name mapping.
  static const categoryIds = {
    'system_essentials': 'System Essentials',
    'macos_system_caches': 'macOS System Caches',
    'sandboxed_apps': 'Sandboxed Apps',
    'browsers': 'Browsers',
    'cloud_storage': 'Cloud Storage',
    'office_apps': 'Office Applications',
    'developer_tools': 'Developer Tools',
    'extended_dev_tools': 'Extended Developer Tools',
    'applications': 'Applications',
    'virtualization': 'Virtualization Tools',
    'orphaned_data': 'Orphaned App Data',
    'apple_silicon': 'Apple Silicon Optimizations',
  };

  /// System bundle ID prefixes.
  static const systemBundlePrefixes = [
    'com.apple.',
    'com.microsoft.',
    'com.google.',
    'com.adobe.',
    'org.mozilla.',
    'com.jetbrains.',
    'com.docker.',
  ];

  /// System bundles that should never be considered orphaned.
  static const systemBundles = [
    'loginwindow',
    'dock',
    'systempreferences',
    'finder',
    'safari',
  ];

  /// Locations to search for installed applications.
  static const appLocations = [
    '/Applications',
    '~/Applications',
    '/System/Applications',
    '/System/Library/CoreServices/Applications',
    '/Users/Shared/Applications',
    '/Applications/Utilities',
  ];

  /// Homebrew paths to search for apps.
  static const homebrewPaths = [
    '/opt/homebrew/Caskroom',
    '/usr/local/Caskroom',
    '/opt/homebrew/Cellar',
    '/usr/local/Cellar',
  ];

  /// Launch agent paths to check.
  static const launchAgentsPaths = [
    '~/Library/LaunchAgents',
    '/Library/LaunchAgents',
    '/Library/LaunchDaemons',
  ];

  /// Categories with their scan patterns.
  static const categoryPatterns = {
    'system_essentials': [
      '~/Library/Caches/*',
      '~/Library/Logs/*',
      '~/.Trash/*',
      '~/Library/Application Support/CrashReporter/*',
      '~/Library/DiagnosticReports/*',
      '~/Library/Caches/com.apple.QuickLook.thumbnailcache',
      '~/Library/Caches/Quick Look/*',
      '~/Library/Caches/com.apple.iconservices*',
      '~/Library/Caches/CloudKit/*',
      '~/Downloads/*.download',
      '~/Downloads/*.crdownload',
      '~/Downloads/*.part',
    ],
    'macos_system_caches': [
      '~/Library/Saved Application State/*',
      '~/Library/Caches/com.apple.spotlight',
      '~/Library/Caches/com.apple.FontRegistry',
      '~/Library/Caches/com.apple.ATS',
      '~/Library/Caches/com.apple.photoanalysisd',
      '~/Library/Caches/com.apple.akd',
      '~/Library/Caches/com.apple.Safari/Webpage Previews/*',
      '~/Library/Application Support/CloudDocs/session/db/*',
    ],
    'browsers': [
      '~/Library/Caches/com.apple.Safari/*',
      '~/Library/Caches/Google/Chrome/*',
      '~/Library/Application Support/Google/Chrome/*/Application Cache/*',
      '~/Library/Application Support/Google/Chrome/*/GPUCache/*',
      '~/Library/Caches/Chromium/*',
      '~/Library/Caches/com.microsoft.edgemac/*',
      '~/Library/Caches/company.thebrowser.Browser/*',
      '~/Library/Caches/BraveSoftware/Brave-Browser/*',
      '~/Library/Caches/Firefox/*',
      '~/Library/Caches/com.operasoftware.Opera/*',
      '~/Library/Caches/com.vivaldi.Vivaldi/*',
      '~/Library/Application Support/Firefox/Profiles/*/cache2/*',
    ],
    'cloud_storage': [
      '~/Library/Caches/com.dropbox.*',
      '~/Library/Caches/com.getdropbox.dropbox',
      '~/Library/Caches/com.google.GoogleDrive',
      '~/Library/Caches/com.baidu.netdisk',
      '~/Library/Caches/com.alibaba.teambitiondisk',
      '~/Library/Caches/com.box.desktop',
      '~/Library/Caches/com.microsoft.OneDrive',
    ],
    'office_apps': [
      '~/Library/Caches/com.microsoft.Word',
      '~/Library/Caches/com.microsoft.Excel',
      '~/Library/Caches/com.microsoft.Powerpoint',
      '~/Library/Caches/com.microsoft.Outlook/*',
      '~/Library/Caches/com.apple.iWork.*',
      '~/Library/Caches/com.kingsoft.wpsoffice.mac',
      '~/Library/Caches/org.mozilla.thunderbird/*',
      '~/Library/Caches/com.apple.mail/*',
    ],
    'developer_tools': [
      '~/.npm/_cacache/*',
      '~/.npm/_logs/*',
      '~/.yarn/cache/*',
      '~/.bun/install/cache/*',
      '~/.cache/pip/*',
      '~/Library/Caches/pip/*',
      '~/.pyenv/cache/*',
      '~/Library/Caches/go-build/*',
      '~/go/pkg/mod/cache/*',
      '~/.cargo/registry/cache/*',
      '~/.kube/cache/*',
      '~/.local/share/containers/storage/tmp/*',
      '~/.aws/cli/cache/*',
      '~/.config/gcloud/logs/*',
      '~/.azure/logs/*',
      '~/Library/Caches/Homebrew/*',
      '~/.gitconfig.lock',
    ],
    'virtualization': [
      '~/Library/Caches/com.vmware.fusion',
      '~/Library/Caches/com.parallels.*',
      '~/VirtualBox VMs/.cache',
      '~/.vagrant.d/tmp/*',
    ],
    'apple_silicon': [
      '~/Library/Caches/com.apple.rosetta.update',
      '~/Library/Caches/com.apple.amp.mediasevicesd',
    ],
  };
}
