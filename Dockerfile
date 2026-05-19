# =============================================================================
# Stage 1: Builder
# =============================================================================
FROM golang:1.25-alpine AS builder

# Install required system dependencies
RUN apk add --no-cache git ca-certificates tzdata

# Create non-root user for final image
RUN adduser -D -g '' appuser

WORKDIR /build

# Copy dependency files first for layer caching
COPY much-to-do/Server/MuchToDo/go.mod much-to-do/Server/MuchToDo/go.sum ./

# Download dependencies
RUN go mod download && go mod verify

# Copy the rest of the source code
COPY much-to-do/Server/MuchToDo/ .

# Build the binary
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build \
    -ldflags="-w -s" \
    -o /build/muchtodo \
    ./cmd/api/main.go

# =============================================================================
# Stage 2: Final Image
# =============================================================================
FROM alpine:3.19

# Install runtime dependencies
RUN apk add --no-cache ca-certificates tzdata curl

# Create non-root user
RUN adduser -D -g '' appuser

WORKDIR /app

# Copy the compiled binary from builder
COPY --from=builder /build/muchtodo .

# Create .env file for Viper to read at runtime
RUN printf 'PORT=8080\nMONGO_URI=mongodb://mongo:27017\nDB_NAME=much_todo_db\nJWT_SECRET_KEY=devsecret\nJWT_EXPIRATION_HOURS=72\nENABLE_CACHE=false\nLOG_LEVEL=info\nLOG_FORMAT=text\n' > /app/.env

# Use non-root user
USER appuser

# Expose application port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Run the binary
ENTRYPOINT ["/app/muchtodo"]