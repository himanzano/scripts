#!/bin/bash

# Default values
TARGET_DIR="."
RECURSIVE=false

# Help function
usage() {
    echo "Usage: $0 [DIRECTORY] [-r|--recursive]"
    echo "Removes all files ending in ':Zone.Identifier'."
    echo ""
    echo "Arguments:"
    echo "  DIRECTORY        Path to the directory to clean (default: current directory)."
    echo "  -r, --recursive  Enable recursive search (default: non-recursive)."
    exit 1
}

# Parse arguments
while [[ "$#" -gt 0 ]]; do
    case $1 in
        -r|--recursive)
            RECURSIVE=true
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            if [[ -z "$DIR_SET" ]]; then
                TARGET_DIR="$1"
                DIR_SET=true
            else
                echo "Error: Unknown argument '$1'"
                usage
            fi
            shift
            ;;
    esac
done

if [ ! -d "$TARGET_DIR" ]; then
    echo "Error: Directory '$TARGET_DIR' does not exist."
    exit 1
fi

echo "Cleaning :Zone.Identifier files in '$TARGET_DIR'..."

if [ "$RECURSIVE" = true ]; then
    echo "Mode: Recursive"
    # Using -print before -delete to list files being removed
    find "$TARGET_DIR" -type f -name "*:Zone.Identifier" -print -delete
else
    echo "Mode: Non-recursive (top-level only)"
    find "$TARGET_DIR" -maxdepth 1 -type f -name "*:Zone.Identifier" -print -delete
fi

echo "Done."
