/// Base URL for the backend API.
///
/// This machine runs the app on the Android emulator ("sdk gphone16k x86 64"),
/// where 10.0.2.2 is a special alias that routes to the host machine's
/// localhost. If you switch to a physical device for testing, this must be
/// changed to the host machine's real LAN IP address (e.g. http://192.168.x.x:5000/api/v1),
/// since the device won't be able to resolve 10.0.2.2.
const String apiBaseUrl = 'http://10.0.3.2:5000/api/v1';
// const String apiBaseUrl = 'http://192.168.0.118:5000/api/v1';

/// Base URL for the backend server itself, without the `/api/v1` prefix.
/// Media file paths returned by the backend (e.g. `media.filePath`, like
/// "/uploads/requests/photo.jpg") are relative to this root, not to
/// [apiBaseUrl] - build full image URLs as '$apiHostUrl$filePath'.
const String apiHostUrl = 'http://10.0.3.2:5000';
// const String apiHostUrl = 'http://192.168.0.118:5000';
