# Setup Java.
# Check installed versions with:
# /usr/libexec/java_home -V
# Set a version with:
# export JAVA_HOME=$(/usr/libexec/java_home -v 19)

java_version="19"
if ask "$os: Setup Java ${java_version}?" Y; then
    if [[ "$os" == "osx" ]]; then
        # 'temurin' is the new name for Adopt OpenJDK.
        brew tap homebrew/cask-versions
        brew install --cask "temurin${java_version}"

    elif [[ "$os" == "ubuntu" ]]; then
        sudo apt-get update -y
        # Try specific version first, fall back to default-jdk
        if apt-cache show "openjdk-${java_version}-jdk" >/dev/null 2>&1; then
            sudo apt-get install -y "openjdk-${java_version}-jdk"
            echo "JAVA_HOME=/usr/lib/jvm/java-${java_version}-openjdk-amd64"
        else
            echo "OpenJDK ${java_version} not available, installing default-jdk..."
            sudo apt-get install -y default-jdk
            echo "Run 'update-java-alternatives -l' to see installed versions"
        fi
    fi
fi

