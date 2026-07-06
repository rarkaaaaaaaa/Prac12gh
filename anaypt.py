import os

def get_size(path):
    """Возвращает размер файла или папки в байтах."""
    # Игнорируем символические ссылки
    if os.path.islink(path):
        return 0

    total_size = 0
    if os.path.isfile(path):
        try:
            total_size = os.path.getsize(path)
        except OSError:
            return 0
    else:
        try:
            for dirpath, _, filenames in os.walk(path):
                # Пропускаем симлинки внутри папок
                if os.path.islink(dirpath):
                    continue
                for filename in filenames:
                    file_path = os.path.join(dirpath, filename)
                    if os.path.islink(file_path):
                        continue
                    try:
                        total_size += os.path.getsize(file_path)
                    except OSError:
                        # Пропускаем файлы, к которым нет доступа
                        continue
        except PermissionError:
            # Пропускаем папки, к которым нет доступа
            return 0
    return total_size

def main():
    current_path = '.'
    items = []

    try:
        entries = os.listdir(current_path)
    except PermissionError:
        print("Нет прав на чтение текущей директории.")
        return

    for item in entries:
        item_path = os.path.join(current_path, item)
        size = get_size(item_path)
        items.append((item, size))

    # Сортировка по размеру (второй элемент кортежа) по убыванию
    items.sort(key=lambda x: x[1], reverse=True)

    for name, size in items:
        mb_size = size / (1024 * 1024)
        print(f"{name}: {mb_size:.2f} МБ ({size} байт)")

if __name__ == "__main__":
    main()
