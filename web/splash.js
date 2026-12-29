// In a file of its own because the server's content security policy runs no
// inline script.
if ('serviceWorker' in navigator) {
  navigator.serviceWorker.getRegistrations().then(function (registrations) {
    for (const registration of registrations) {
      registration.unregister();
    }
  });
}
window.addEventListener('flutter-first-frame', function () {
  const splash = document.getElementById('splash');
  if (!splash) return;
  splash.style.opacity = '0';
  setTimeout(function () { splash.remove(); }, 300);
});
