// Firefly III sends the OAuth answer here. flutter_web_auth_2 listens in
// the tab that opened this one: by message where the opener survived, and
// through localStorage where it did not.
const answer = window.location.href;
if (window.opener) {
  window.opener.postMessage(
    { 'flutter-web-auth-2': answer },
    window.location.origin,
  );
} else {
  localStorage.setItem('flutter-web-auth-2', answer);
}
window.close();
