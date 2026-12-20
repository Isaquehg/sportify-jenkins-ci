FROM jenkins/jenkins:lts

USER root

# Update package lists
RUN apt-get update

# Install Node
ENV NODE_VERSION=20.11.1
RUN apt install -y curl
RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
ENV NVM_DIR=/root/.nvm
RUN . "$NVM_DIR/nvm.sh" && nvm install ${NODE_VERSION}
RUN . "$NVM_DIR/nvm.sh" && nvm use v${NODE_VERSION}
RUN . "$NVM_DIR/nvm.sh" && nvm alias default v${NODE_VERSION}
ENV PATH="/root/.nvm/versions/node/v${NODE_VERSION}/bin/:${PATH}"
RUN node --version
RUN npm --version

# Install Corepack
RUN npm install -g corepack

# Install latest stable Yarn version using Corepack
RUN corepack prepare yarn@1.22.22 --activate

# Verify Yarn installation
RUN yarn --version

# Install mailutils
RUN apt-get install -y mailutils

# Clean package manager cache
RUN apt-get clean

# Expose Jenkins port
EXPOSE 8080
