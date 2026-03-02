# Configure Terraform.
if ask "$os: Setup Terraform and Terraform Lint?" Y; then
    if [[ "$os" == "osx" ]]; then
        brew install terraform
        brew tap wata727/tflint
        brew install tflint

        # Now that terraform is installed, we can enable auto-completion.
        # Note that this won't take effect until the shell is restarted.
        terraform -install-autocomplete

    elif [[ "$os" == "ubuntu" ]]; then
        # Install HashiCorp GPG key and repository
        sudo apt-get update -y
        sudo apt-get install -y gnupg software-properties-common curl

        # Add HashiCorp GPG key
        curl -fsSL https://apt.releases.hashicorp.com/gpg | \
            sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

        # Add HashiCorp repository
        echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] \
https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
            sudo tee /etc/apt/sources.list.d/hashicorp.list

        # Install terraform
        sudo apt-get update -y
        sudo apt-get install -y terraform

        # Install tflint
        curl -s https://raw.githubusercontent.com/terraform-linters/tflint/master/install_linux.sh | bash

        # Enable auto-completion
        terraform -install-autocomplete
    fi
fi

