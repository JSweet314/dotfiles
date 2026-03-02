# sourceenv - Source environment variables from a .env file
# POSIX-compatible implementation for bash and zsh

sourceenv() {
    local env_file="${1:-.env}"

    if [ "$1" = "-h" ]; then
        echo "usage: sourceenv [<path_to_env_file>]"
        echo "  Sources environment variable definitions from a .env file"
        echo "  Format: KEY=VALUE (quotes optional)"
        return 0
    fi

    if [ ! -f "$env_file" ]; then
        echo "error: ${env_file} not found"
        echo "usage: sourceenv [<path_to_env_file>]"
        return 1
    fi

    while IFS= read -r line || [ -n "$line" ]; do
        # Skip empty lines and comments
        case "$line" in
            ''|'#'*) continue ;;
            *) ;;
        esac

        # Skip lines that are only whitespace
        case "$line" in
            *[!\ ]*) ;;
            *) continue ;;
        esac

        # Extract variable name and value using parameter expansion
        var_name="${line%%=*}"
        var_value="${line#*=}"

        # Validate variable name format
        case "$var_name" in
            [A-Za-z_]*) ;;
            *) continue ;;
        esac

        # Strip surrounding quotes if present
        case "$var_value" in
            \"*\")
                var_value="${var_value#\"}"
                var_value="${var_value%\"}"
                ;;
            \'*\')
                var_value="${var_value#\'}"
                var_value="${var_value%\'}"
                ;;
        esac

        echo "${var_name}: set"
        export "${var_name}=${var_value}"
    done < "$env_file"
}
