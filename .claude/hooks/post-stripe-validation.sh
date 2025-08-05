#!/bin/bash

# NextJS Stripe Template - Post-Stripe Validation Hook
# Executes after editing Stripe-related files

# Read the JSON input from Claude Code
INPUT=$(cat)

# Extract file path from the JSON input
FILE_PATH=$(echo "$INPUT" | grep -o '"file_path":"[^"]*' | cut -d'"' -f4)

# If no file path in input, try to extract from tool_input
if [ -z "$FILE_PATH" ]; then
    FILE_PATH=$(echo "$INPUT" | grep -o '"tool_input":{[^}]*"file_path":"[^"]*' | grep -o '"file_path":"[^"]*' | cut -d'"' -f4)
fi

# Skip if no file path found
if [ -z "$FILE_PATH" ]; then
    exit 0
fi

# Change to project directory
cd "$CLAUDE_PROJECT_DIR" 2>/dev/null || exit 0

# Check if file is Stripe-related
if [[ "$FILE_PATH" == *stripe* ]] || [[ "$FILE_PATH" == *payment* ]] || [[ "$FILE_PATH" == *checkout* ]] || [[ "$FILE_PATH" == *webhook* ]]; then
    
    echo "💳 Validating Stripe implementation in $(basename "$FILE_PATH")..."
    
    # Check for API version pinning
    if grep -q "new Stripe" "$FILE_PATH" 2>/dev/null; then
        if ! grep -q "apiVersion.*2023-10-16\|apiVersion.*2024" "$FILE_PATH" 2>/dev/null; then
            echo "  ⚠️  Pin Stripe API version (e.g., apiVersion: '2023-10-16')"
        else
            echo "  ✅ Stripe API version pinned"
        fi
        
        # Check for environment variable usage
        if ! grep -q "process\.env\.STRIPE_SECRET_KEY\|process\.env\.STRIPE_PUBLISHABLE_KEY" "$FILE_PATH" 2>/dev/null; then
            echo "  ⚠️  Use environment variables for Stripe keys"
        else
            echo "  ✅ Using environment variables for keys"
        fi
    fi
    
    # Webhook-specific validations
    if [[ "$FILE_PATH" == *webhook* ]] || [[ "$FILE_PATH" == */api/webhooks/* ]]; then
        
        # Check for signature verification
        if ! grep -q "constructEvent\|stripe\.webhooks\.constructEvent\|verifyHeader" "$FILE_PATH" 2>/dev/null; then
            echo "  ❌ CRITICAL: Missing webhook signature verification!"
            echo "     Add: stripe.webhooks.constructEvent(body, sig, secret)"
        else
            echo "  ✅ Webhook signature verification present"
        fi
        
        # Check for common event handlers
        if ! grep -q "payment_intent\.succeeded\|payment_intent\.payment_failed" "$FILE_PATH" 2>/dev/null; then
            echo "  💡 Consider handling payment_intent.succeeded event"
        fi
        
        if ! grep -q "customer\.subscription" "$FILE_PATH" 2>/dev/null; then
            echo "  💡 Consider handling subscription events if using subscriptions"
        fi
        
        # Check for proper error responses
        if ! grep -q "return.*Response.*400\|return.*Response.*500" "$FILE_PATH" 2>/dev/null; then
            echo "  ⚠️  Add proper HTTP error responses (400, 500)"
        fi
    fi
    
    # Payment flow validations
    if grep -q "amount" "$FILE_PATH" 2>/dev/null; then
        # Check for proper amount handling (should be in cents)
        if ! grep -q "amount.*\* *100\|cents\|smallest currency unit" "$FILE_PATH" 2>/dev/null; then
            echo "  ⚠️  Ensure amounts are in cents (amount * 100)"
        fi
    fi
    
    # Check for proper error handling
    if ! grep -q "try.*catch\|\.catch\|StripeError" "$FILE_PATH" 2>/dev/null; then
        echo "  ⚠️  Add proper Stripe error handling (try/catch with StripeError)"
    fi
    
    # Check for metadata usage
    if grep -q "stripe\.customers\.create\|stripe\.paymentIntents\.create" "$FILE_PATH" 2>/dev/null; then
        if ! grep -q "metadata" "$FILE_PATH" 2>/dev/null; then
            echo "  💡 Consider adding metadata for tracking and debugging"
        fi
    fi
    
    # Security check for exposed keys
    if grep -q "sk_live_\|sk_test_" "$FILE_PATH" 2>/dev/null; then
        echo "  🚨 CRITICAL: Hardcoded Stripe secret key detected!"
        echo "     Move to environment variables immediately!"
        exit 2  # Exit with error code to block the operation
    fi
fi

# Check for payment-related test files
if [[ "$FILE_PATH" == *.test.* ]] || [[ "$FILE_PATH" == *.spec.* ]]; then
    if [[ "$FILE_PATH" == *stripe* ]] || [[ "$FILE_PATH" == *payment* ]]; then
        echo "🧪 Payment test file detected"
        echo "  Remember to mock Stripe API calls in tests"
    fi
fi

exit 0