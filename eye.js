var EYE = '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle></svg>';
var EYE_OFF = '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M17.9 17.9A10.9 10.9 0 0 1 12 20c-7 0-11-8-11-8a18.5 18.5 0 0 1 5.1-5.9M9.9 4.2A9.1 9.1 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.2 3.2M14.1 14.1a3 3 0 1 1-4.2-4.2"></path><line x1="1" y1="1" x2="23" y2="23"></line></svg>';

document.querySelectorAll('input[type="password"]').forEach(function (input) {
  var wrap = document.createElement('div');
  wrap.style.cssText = 'position:relative;display:block;width:100%;';
  input.parentNode.insertBefore(wrap, input);
  wrap.appendChild(input);

  input.style.width = '100%';
  input.style.boxSizing = 'border-box';
  input.style.paddingRight = '48px';

  var button = document.createElement('button');
  button.type = 'button';
  button.style.cssText = 'position:absolute;top:50%;right:14px;transform:translateY(-50%);display:flex;align-items:center;justify-content:center;width:auto;height:auto;margin:0;padding:0;background:transparent;border:0;border-radius:0;box-shadow:none;color:#aaa;line-height:0;cursor:pointer;-webkit-appearance:none;appearance:none;';
  button.setAttribute('aria-label', 'Show password');
  button.innerHTML = EYE;
  wrap.appendChild(button);

  button.addEventListener('mouseenter', function () { button.style.color = '#fff'; });
  button.addEventListener('mouseleave', function () { button.style.color = '#aaa'; });

  button.addEventListener('click', function () {
    var show = input.type === 'password';
    input.type = show ? 'text' : 'password';
    button.innerHTML = show ? EYE_OFF : EYE;
    button.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
  });
});