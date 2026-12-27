const appName = 'Bookish';

// The Android release build supplies the same version as the signed package.
// ignore: do_not_use_environment
const appVersion = String.fromEnvironment(
  'BOOKISH_VERSION',
  defaultValue: '0.1.0+1',
);

const appIconAsset = 'assets/icon/bookish_app_icon.png';
