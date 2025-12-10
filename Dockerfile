# Top-level Dockerfile for Part 2
FROM docker:24.0-dind

# Install basic tools and CA certificates
RUN apk add --no-cache bash curl ca-certificates && \
    update-ca-certificates

# Install kubectl
RUN curl -L "https://storage.googleapis.com/kubernetes-release/release/$(curl -s https://storage.googleapis.com/kubernetes-release/release/stable.txt)/bin/linux/amd64/kubectl" \
    -o /usr/local/bin/kubectl && \
    chmod +x /usr/local/bin/kubectl

# Install Helm
RUN curl -L https://get.helm.sh/helm-v3.15.0-linux-amd64.tar.gz | tar zx && \
    mv linux-amd64/helm /usr/local/bin/helm && \
    chmod +x /usr/local/bin/helm && \
    rm -rf linux-amd64

# Copy k3d binary from local filesystem
COPY k3d-linux-amd64 /usr/local/bin/k3d
RUN chmod +x /usr/local/bin/k3d && \
    k3d version

WORKDIR /workspace

# Copy project into the image
COPY wiki-service/ wiki-service/
COPY wiki-chart/ wiki-chart/
COPY start.sh .

# Make sure start.sh is executable
RUN chmod +x start.sh

EXPOSE 8080

# IMPORTANT: make our script the entrypoint
ENTRYPOINT ["/workspace/start.sh"]
