#!/bin/bash

# Sprawdzenie statusu usługi Docker
if systemctl is-active --quiet docker; then
    echo "Usługa Docker już działa."
else
    echo "Usługa Docker nie działa. Próba uruchomienia..."
    sudo systemctl start docker

    # Weryfikacja, czy usługa wystartowała poprawnie
    if systemctl is-active --quiet docker; then
        echo "Sukces: usługa Docker została uruchomiona."
    else
        echo "Błąd: nie udało się uruchomić usługi Docker." >&2
        exit 1
    fi
fi