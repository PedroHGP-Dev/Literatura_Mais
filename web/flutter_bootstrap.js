{{flutter_js}}
{{flutter_build_config}}

if ('serviceWorker' in navigator && _flutter.buildConfig.builds.some(
  (build) => build.mainJsPath === 'main.dart.js' && build.renderer === 'canvaskit'
)) {
  navigator.serviceWorker.register('literatura_offline.js').catch(console.warn);
}

_flutter.loader.load({
  config: {
    canvasKitBaseUrl: new URL('canvaskit/', document.baseURI).href,
    fontFallbackBaseUrl: new URL('fonts/', document.baseURI).href,
  },
});
