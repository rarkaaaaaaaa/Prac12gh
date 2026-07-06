#!/usr/bin/env bash

# Функция для получения человекочитаемого размера (использует du)
get_human_readable_size() {
    local path="$1"
    du -sh "$path" 2>/dev/null | cut -f1
}

# Функция для получения размера в байтах (для корректной сортировки)
get_size_in_bytes() {
    local path="$1"
    du -sb "$path" 2>/dev/null | cut -f1
}

# Основная функция анализа
analyze_current_directory() {
    local items=()
    local sizes=()

    # Цикл по всем элементам (файлы и директории) в текущей директории
    # Используем find, чтобы корректно обрабатывать имена с пробелами и спецсимволами
    while IFS= read -r -d '' item; do
        # Пропускаем саму текущую директорию (.)
        [[ "$item" == "." ]] && continue

        items+=("$item")
        sizes+=("$(get_size_in_bytes "$item")")
    done < <(find . -maxdepth 1 -mindepth 1 -print0)

    # Создаем временный массив для сортировки: "размер имя"
    local sorted_data=()
    for i in "${!items[@]}"; do
        sorted_data+=("${sizes[$i]} ${items[$i]}")
    done

    # Сортируем по числовому значению размера (от большего к меньшему)
    # sort -nr: numeric reverse
    printf '%s\n' "${sorted_data[@]}" | sort -nr | while read -r size_bytes item_path; do
        local human_size
        human_size=$(get_human_readable_size "$item_path")

        # Выводим результат: размер (человекочитаемый) | путь
        printf "%-10s | %s\n" "$human_size" "$item_path"
    done
}

# Точка входа
main() {
    echo "Анализ размеров файлов и директорий в: $(pwd)"
    echo "--------------------------------------------------"
    analyze_current_directory
}

main "$@"
