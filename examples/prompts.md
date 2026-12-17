# Example prompts

Copy, paste, and replace the placeholders. The more precise the starting point, the fewer files Claude has to open.

## You have an error message

> Using lean-code-debug: here is my project (zip attached). I get this error when I click "Save":
> `TypeError: Cannot read properties of undefined (reading 'id')` at `UserCard.jsx:58`.
> Find the cause.

## You know the feature, not the file

> Use lean-code-debug. The password reset email is never sent. Trace the reset flow from the route to the mail sender and tell me where it breaks.

## You have a stack trace

> Use lean-code-debug on the attached zip. Here is the stack trace:
> ```
> File "app/services/billing.py", line 120, in charge
> KeyError: 'plan_id'
> ```
> Open only what is needed and follow the callers.

## A GitHub repository

> Use lean-code-debug on `owner/repo` (branch `develop`). Why does `npm run build` fail with "Module not found: ./Chart"?

## Understanding, not debugging

> Use lean-code-debug. Explain how authentication works in this project. Start from the login route and stop once you reach the token validation.

## Explicitly allowing a full read

> I know it costs more. Read the whole `src/payments` folder and review it for race conditions.

## Tips

- Paste the **exact** error text. Paraphrases cannot be searched.
- Name the screen, route, or function when you know it.
- If a previous answer missed, add one new fact (a log line, a step to reproduce) instead of asking Claude to "look again everywhere".
