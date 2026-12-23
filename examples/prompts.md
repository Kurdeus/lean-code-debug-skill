# Example prompts

Attach your project (or name a GitHub repository), then adapt one of these.

## Crash with a stack trace
```text
The app crashes with:
TypeError: Cannot read properties of undefined (reading 'id')
at UserCard.jsx:58
Find the cause and suggest a minimal fix.
```

## Error message only
```text
Login fails with "Invalid token". Find where it is thrown and why.
```

## Understand a feature
```text
How does the book download feature work? Start from the download button.
```

## Change a feature
```text
Add a retry to the upload request. Change as little as possible.
```

## Upgrade a dependency
```text
Upgrade <package> to <version>. Check the lock file and list the affected call sites.
```

## GitHub repository
```text
In owner/repo, find why the /health endpoint returns 500.
```
