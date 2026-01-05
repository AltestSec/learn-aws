# Git Pre-Receive Hook for Branch Protection

This directory contains a Git pre-receive hook that prevents direct pushes to the main branch for non-admin users, enforcing a pull request workflow.

## Features

- **Branch Protection**: Prevents direct pushes to the main branch
- **Admin Override**: Allows designated admin users to push directly
- **CI/CD Support**: Bypasses restrictions for automated systems
- **Pull Request Detection**: Allows PR merges even for non-admin users
- **Commit Message Validation**: Warns about non-conventional commit formats
- **Detailed Logging**: Provides clear feedback on why pushes are rejected

## Installation

### For Self-Hosted Git Repositories

1. **Install on Git Server**:
   ```bash
   ./git-hooks/install-hooks.sh server /path/to/your/repo.git
   ```

2. **Configure Admin Users**:
   Edit `git-hooks/pre-receive` and update the `ADMIN_USERS` array:
   ```bash
   ADMIN_USERS=("admin" "devops" "your-username")
   ```

3. **Test the Hook**:
   ```bash
   ./git-hooks/install-hooks.sh test
   ./git-hooks/test-hook.sh
   ```

### For GitHub Repositories

GitHub provides built-in branch protection that's more comprehensive:

```bash
./git-hooks/install-hooks.sh github
```

Follow the displayed instructions to set up GitHub branch protection rules.

### For GitLab Repositories

GitLab also provides push rules and branch protection:

1. Go to Project Settings > Repository
2. Expand "Push Rules" section
3. Configure branch protection for main branch
4. Set up merge request requirements

## Configuration

### Admin Users
Edit the `ADMIN_USERS` array in `git-hooks/pre-receive`:
```bash
ADMIN_USERS=("admin" "devops" "infrastructure-team" "your-username")
```

### CI/CD Bypass Users
Configure service accounts that should bypass restrictions:
```bash
BYPASS_USERS=("github-actions[bot]" "dependabot[bot]" "gitlab-ci")
```

### Protected Branch
Change the protected branch name if needed:
```bash
PROTECTED_BRANCH="main"  # or "master", "production", etc.
```

## How It Works

### For Non-Admin Users
1. **Direct Push Attempt**: Rejected with helpful error message
2. **Feature Branch Push**: Allowed normally
3. **Pull Request Merge**: Allowed if user has merge permissions

### For Admin Users
1. **Direct Push**: Allowed with commit message validation
2. **All Operations**: Full access to protected branch

### For CI/CD Systems
1. **Automated Pushes**: Bypassed completely
2. **Deployment Scripts**: No restrictions

## Workflow Enforcement

When a non-admin user tries to push directly to main:

```
[REJECTED] Direct pushes to 'main' branch are not allowed
[REJECTED] User 'developer' does not have admin privileges

Please use the following workflow instead:
  1. Create a feature branch: git checkout -b feature/your-feature
  2. Make your changes and commit them
  3. Push your branch: git push origin feature/your-feature
  4. Create a Pull Request to merge into main
  5. Wait for review and approval

If you need emergency access, contact one of the administrators:
  - admin
  - devops
  - infrastructure-team
```

## Testing

### Manual Testing
```bash
# Create test script
./git-hooks/install-hooks.sh test

# Run tests
./git-hooks/test-hook.sh
```

### Test Scenarios
1. **Admin user push to main**: ✅ Should succeed
2. **Regular user push to main**: ❌ Should fail
3. **Regular user push to feature branch**: ✅ Should succeed
4. **CI/CD system push to main**: ✅ Should succeed
5. **Pull request merge**: ✅ Should succeed

## Integration with CI/CD

### GitHub Actions
The hook automatically detects GitHub Actions pushes:
```yaml
# In your workflow
- name: Push to main
  run: git push origin main
  # This will be allowed because GITHUB_ACTOR is detected
```

### GitLab CI
Configure the bypass user:
```bash
BYPASS_USERS=("gitlab-ci" "your-gitlab-runner-user")
```

## Security Considerations

1. **Hook Bypass**: Users with server access could potentially bypass hooks
2. **GitHub/GitLab**: Use platform-native branch protection for better security
3. **Admin List**: Keep the admin user list minimal and up-to-date
4. **Audit Logging**: Monitor Git server logs for hook activity

## Troubleshooting

### Hook Not Working
1. Check file permissions: `chmod +x /path/to/repo.git/hooks/pre-receive`
2. Verify hook location: Must be in `hooks/` directory of bare repository
3. Test hook manually: Use the test script

### False Rejections
1. Check username detection logic
2. Verify admin user list configuration
3. Ensure CI/CD users are in bypass list

### Performance Issues
1. Hook runs on every push - keep logic lightweight
2. Avoid external API calls in the hook
3. Consider caching for user validation

## Best Practices

1. **Keep Admin List Small**: Only essential users should have direct push access
2. **Regular Audits**: Review and update admin/bypass user lists
3. **Documentation**: Keep team informed about the workflow requirements
4. **Emergency Procedures**: Have a process for urgent hotfixes
5. **Monitoring**: Log hook activity for security auditing

## Alternative Solutions

### GitHub Branch Protection
- More comprehensive than Git hooks
- Integrates with status checks and reviews
- Cannot be bypassed by server access

### GitLab Push Rules
- Similar to GitHub branch protection
- Supports custom validation rules
- Integrated with merge request workflow

### Bitbucket Branch Permissions
- Fine-grained access control
- Supports different permission levels
- Integrates with pull request workflow