#!/bin/bash

# Git Hooks Installation Script
# Installs the pre-receive hook on the Git server

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to install hook in bare repository
install_server_hook() {
    local repo_path=$1
    
    if [ ! -d "$repo_path" ]; then
        print_error "Repository path does not exist: $repo_path"
        return 1
    fi
    
    if [ ! -d "$repo_path/hooks" ]; then
        print_error "Not a valid Git repository (no hooks directory): $repo_path"
        return 1
    fi
    
    # Copy the pre-receive hook
    cp "$(dirname "$0")/pre-receive" "$repo_path/hooks/pre-receive"
    chmod +x "$repo_path/hooks/pre-receive"
    
    print_success "Pre-receive hook installed in: $repo_path"
}

# Function to install hook for GitHub Enterprise or GitLab
install_github_protection() {
    print_status "For GitHub repositories, you can also set up branch protection rules:"
    echo ""
    echo "1. Go to your repository on GitHub"
    echo "2. Navigate to Settings > Branches"
    echo "3. Add a branch protection rule for 'main'"
    echo "4. Enable the following options:"
    echo "   - Require pull request reviews before merging"
    echo "   - Require status checks to pass before merging"
    echo "   - Require branches to be up to date before merging"
    echo "   - Restrict pushes that create files larger than 100MB"
    echo "   - Restrict who can push to matching branches"
    echo ""
    print_warning "Note: GitHub branch protection is more comprehensive than Git hooks"
}

# Function to create a test script
create_test_script() {
    cat > "$(dirname "$0")/test-hook.sh" << 'EOF'
#!/bin/bash

# Test script for the pre-receive hook
# This simulates what happens when someone tries to push to main

echo "=== Testing Pre-Receive Hook ==="

# Test 1: Admin user push (should succeed)
echo "Test 1: Admin user push"
export USER="admin"
echo "refs/heads/main" | bash git-hooks/pre-receive
echo "Result: $?"
echo ""

# Test 2: Regular user push (should fail)
echo "Test 2: Regular user push"
export USER="developer"
echo "refs/heads/main" | bash git-hooks/pre-receive
echo "Result: $?"
echo ""

# Test 3: Push to feature branch (should succeed)
echo "Test 3: Push to feature branch"
export USER="developer"
echo "refs/heads/feature/test" | bash git-hooks/pre-receive
echo "Result: $?"
echo ""

# Test 4: CI/CD user push (should succeed)
echo "Test 4: CI/CD user push"
export USER="github-actions[bot]"
echo "refs/heads/main" | bash git-hooks/pre-receive
echo "Result: $?"

echo "=== Test Complete ==="
EOF

    chmod +x "$(dirname "$0")/test-hook.sh"
    print_success "Test script created: $(dirname "$0")/test-hook.sh"
}

# Main installation function
main() {
    echo "=== Git Pre-Receive Hook Installation ==="
    echo ""
    
    case "${1:-help}" in
        "server")
            if [ -z "$2" ]; then
                print_error "Please provide the path to your bare Git repository"
                echo "Usage: $0 server /path/to/repo.git"
                exit 1
            fi
            install_server_hook "$2"
            ;;
        "github")
            install_github_protection
            ;;
        "test")
            create_test_script
            print_status "Run the test with: ./git-hooks/test-hook.sh"
            ;;
        "help"|*)
            echo "Usage: $0 [command] [options]"
            echo ""
            echo "Commands:"
            echo "  server <path>  Install hook in bare Git repository"
            echo "  github         Show GitHub branch protection setup"
            echo "  test           Create test script for the hook"
            echo "  help           Show this help message"
            echo ""
            echo "Examples:"
            echo "  $0 server /var/git/myproject.git"
            echo "  $0 github"
            echo "  $0 test"
            echo ""
            echo "Configuration:"
            echo "  Edit git-hooks/pre-receive to configure:"
            echo "  - ADMIN_USERS: List of admin usernames"
            echo "  - BYPASS_USERS: CI/CD service accounts"
            echo "  - PROTECTED_BRANCH: Branch to protect (default: main)"
            ;;
    esac
}

# Run main function
main "$@"