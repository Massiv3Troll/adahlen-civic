(function () {
  var preference = 'system';
  try { preference = localStorage.getItem('civic-appearance') || 'system'; } catch (error) {}
  function apply(value) {
    if (value === 'light' || value === 'dark') document.documentElement.dataset.theme = value;
    else delete document.documentElement.dataset.theme;
  }
  apply(preference);
  function initialize() {
    var control = document.querySelector('.appearance-control');
    if (!control) return;
    var select = control.querySelector('select');
    select.value = ['system', 'light', 'dark'].includes(preference) ? preference : 'system';
    control.hidden = false;
    select.addEventListener('change', function () {
      apply(select.value);
      try { localStorage.setItem('civic-appearance', select.value); } catch (error) {}
    });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', initialize);
  else initialize();
})();