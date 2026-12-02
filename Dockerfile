FROM golang:1.27.0-alpine AS build

WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /out/bearly-secure ./cmd/server
RUN CGO_ENABLED=0 go build -trimpath -o /out/bearly-attacker-lab ./cmd/attackerlab

FROM alpine:3.22
RUN apk add --no-cache ca-certificates && addgroup -S bearly && adduser -S -G bearly bearly
WORKDIR /app
COPY --from=build /out/bearly-secure /app/bearly-secure
COPY --from=build /out/bearly-attacker-lab /app/bearly-attacker-lab
COPY --chown=bearly:bearly /data/uploads/mystery-shack-tax-exemption.pdf /app/data/uploads/mystery-shack-tax-exemption.pdf
COPY --chown=bearly:bearly attacker-lab/ ./attacker-lab/
COPY --chown=bearly:bearly web/ ./web/
RUN chown -R bearly:bearly /app/data
USER bearly
EXPOSE 3030 4040
CMD ["./bearly-secure"]
