ZIG ?= zig
ZIGFLAGS ?= -O small
LDLIBS := $(shell pkg-config --libs libnotify)

PREFIX ?= /usr/local
BINDIR ?= $(PREFIX)/bin
SERVICE_DIR ?= $(HOME)/.config/systemd/user

TARGET := bin/upgrade_notify
SOURCE := src/main.zig

SERVICE_SRC := resources/upgrade_notify.service
TIMER_SRC := resources/upgrade_notify.timer

.PHONY: all install service uninstall service-remove clean

all: $(TARGET)

$(TARGET): $(SOURCE) | bin
	@$(ZIG) build-exe $(SOURCE) $(ZIGFLAGS) -femit-bin=$(TARGET) $(LDLIBS) -lc

bin:
	@mkdir -p bin

install: $(TARGET)
	install -Dm755 $(TARGET) $(BINDIR)/upgrade_notify

service:
	install -Dm644 $(SERVICE_SRC) $(SERVICE_DIR)/upgrade_notify.service
	install -Dm644 $(TIMER_SRC) $(SERVICE_DIR)/upgrade_notify.timer
	@systemctl --user daemon-reload
	@systemctl --user enable --now upgrade_notify.timer

uninstall:
	@rm $(BINDIR)/upgrade_notify

service-remove:
	@systemctl --user disable --now upgrade_notify.timer
	@rm $(SERVICE_DIR)/upgrade_notify.service
	@rm $(SERVICE_DIR)/upgrade_notify.timer
	@systemctl --user daemon-reload

clean:
	@rm -r bin
