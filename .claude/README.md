# NextJS Stripe Template - Claude Code Hooks

This directory contains automated hooks for Claude Code that enforce best practices, security, and code quality for the NextJS Stripe template project.

## 📋 Overview

The hooks system automatically:
- ✅ Validates code quality and formatting
- ✅ Enforces Stripe integration best practices  
- ✅ Runs security checks for exposed secrets
- ✅ Executes relevant tests based on changes
- ✅ Ensures production readiness
- ✅ Provides intelligent fix suggestions

## 🎯 Hook Events

### SessionStart
**When:** Claude Code session starts
**Purpose:** Environment validation and context loading
**Script:** `hooks/session-start.sh`

### PreToolUse
**When:** Before file operations (Read/Edit/Write)
**Purpose:** Security validation and pattern analysis
**Script:** `hooks/pre-file-validation.sh`

### PostToolUse
**When:** After file modifications
**Purpose:** Code quality enforcement and Stripe validation
**Scripts:** 
- `hooks/post-code-quality.sh` - Formatting, linting, type checking
- `hooks/post-stripe-validation.sh` - Stripe-specific validations

### Stop
**When:** Task completion
**Purpose:** Comprehensive quality gates
**Script:** `hooks/stop-quality-gate.sh`

## 🛠️ Helper Scripts

Additional utility scripts that can be run manually or called by hooks:

- **`check-patterns.sh`** - Validates code patterns and structure
- **`security-scan.sh`** - Comprehensive security vulnerability scan
- **`test-runner.sh`** - Intelligent test execution based on changes

## 📦 Installation

The hooks are automatically configured in `.claude/settings.json` and will be active after restarting Claude Code.

## 🔧 Manual Execution

You can manually run any hook script:

```bash
# Run session start checks
./.claude/hooks/session-start.sh

# Run security scan
./.claude/hooks/security-scan.sh

# Run pattern checks
./.claude/hooks/check-patterns.sh

# Run tests for a specific file
./.claude/hooks/test-runner.sh src/app/api/stripe/route.ts
```

## ⚙️ Configuration

The hooks configuration is stored in `.claude/settings.json`. To modify hook behavior:

1. Edit `.claude/settings.json`
2. Restart Claude Code for changes to take effect
3. Use `/hooks` command to verify registration

## 🔒 Security Features

The hooks automatically check for:
- Exposed API keys (Stripe, database, JWT)
- SQL injection vulnerabilities
- XSS risks
- Unvalidated API inputs
- Missing authentication
- Console.log statements in production code

## 📝 Code Quality Features

Automatic enforcement of:
- Prettier formatting
- ESLint rules
- TypeScript type checking
- Proper error handling
- Stripe API version pinning
- Webhook signature verification
- Amount handling in cents

## 🧪 Testing Features

- Runs relevant tests based on file changes
- API route testing for `/api/*` changes
- Component testing for `/components/*` changes
- Utility testing for `/lib/*` or `/utils/*` changes
- Payment-specific tests for Stripe-related files

## ⚠️ Blocking Conditions

The hooks will block operations when:
- Live Stripe keys are hardcoded in source
- Critical security vulnerabilities are detected
- Build failures occur (in Stop hook)

## 📊 Output

Hooks provide colored, formatted output:
- ✅ Success indicators
- ⚠️ Warnings for non-critical issues
- ❌ Errors for critical problems
- 💡 Suggestions for improvements
- 📝 Informational messages

## 🔄 Updates

To update the hooks:
1. Modify the relevant script in `.claude/hooks/`
2. Ensure the script is executable: `chmod +x .claude/hooks/*.sh`
3. Test the script manually before restarting Claude Code

## 🐛 Troubleshooting

If hooks aren't working:
1. Check scripts are executable: `ls -la .claude/hooks/`
2. Verify `.claude/settings.json` syntax
3. Run scripts manually to check for errors
4. Use `claude --debug` for detailed hook execution logs
5. Check `/hooks` command output in Claude Code

## 📚 Best Practices

1. Keep hook scripts fast (< 60s timeout)
2. Use error handling in scripts (`|| true` for non-critical)
3. Provide clear, actionable feedback
4. Don't block on warnings, only critical errors
5. Test scripts manually before deployment

## 🤝 Contributing

To add new hooks or improve existing ones:
1. Create/modify scripts in `.claude/hooks/`
2. Update `.claude/settings.json` if adding new triggers
3. Document changes in this README
4. Test thoroughly before committing