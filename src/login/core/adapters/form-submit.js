/**
 * Adapter for handling Keycloak form submissions.
 * Validates the target action URL (same-origin) before creating and submitting a hidden form.
 */
import { safeUrl } from '@/login/core/adapters/kc-ctx';

export function useFormSubmit() {
  const submitKCForm = ({ action, method, fields }) => {
    const validatedAction = safeUrl(action, '');
    if (!validatedAction) {
      console.error('[form-submit] Refusing to submit form to invalid or off-origin action URL');
      return;
    }

    const form = document.createElement('form');
    form.method = method;
    form.action = validatedAction;

    Object.entries(fields).forEach(([name, value]) => {
      const input = document.createElement('input');
      input.type = 'hidden';
      input.name = name;
      input.value = value;
      form.appendChild(input);
    });

    document.body.appendChild(form);
    form.submit();
  };

  return { submitKCForm };
}
