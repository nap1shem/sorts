import json
from datetime import datetime

def sort_schedule(input_file_path, output_file_path):
    # Читаем исходный файл
    with open(input_file_path, 'r', encoding='utf-8') as f:
        lines = [line.strip() for line in f.readlines() if line.strip()]

    pairs = []
    current_subject = None
    current_teacher = None

    i = 0
    while i < len(lines):
        line = lines[i]

        # Вспомогательные проверки
        def is_date(s):
            return s.count('.') == 2 and len(s) == 10

        def is_time(s):
            return ':' in s

        def is_type(s):
            return s in ['лек','сем','зач','экз', 'пр', 'лаб']

        # Обнаружили начало нового предмета
        if not is_date(line) and not is_time(line) and not is_type(line):
            current_subject = line.strip('{} ')
            current_teacher = None
            i +=1

            # Проверяем следующая строка преподаватель?
            if i < len(lines) and lines[i].startswith('Преподаватель:'):
                current_teacher = lines[i].replace('Преподаватель:', '').strip()
                i +=1
            continue


        # Парсим одну отдельную пару
        # Пара может быть 3 или 4 строки
        type_hint = lines[i]

        if is_type(type_hint):
            # Вариант 1: 4 строки: тип, дата, время начала, время конца
            date = lines[i+1]
            time_start = lines[i+2]
            time_end = lines[i+3] if i+3 < len(lines) else ''
            pair_type = type_hint
            step = 4
        else:
            # Вариант 2: 3 строки: дата, время начала, время конца
            date = lines[i]
            time_start = lines[i+1]
            time_end = lines[i+2] if i+2 < len(lines) else ''
            pair_type = ''
            step = 3

        # Исправляем самый мерзкий баг: когда тип пары прилипает табом в конец времени
        if '\t' in time_end:
            time_end, tab_type = time_end.split('\t', 1)
            if is_type(tab_type):
                pair_type = tab_type

        # Убираем лишний дефис в конце времени начала
        time_start = time_start.rstrip('-')

        full_time = f"{time_start}--{time_end}"

        # Защита от None в названии
        if current_subject is None:
            name = pair_type
        elif pair_type:
            name = f"{current_subject} ({pair_type})"
        else:
            name = current_subject

        pairs.append({
            "date": date,
            "time": full_time,
            "name": name,
            "teacher": current_teacher if current_teacher is not None else ""
        })

        i += step


    # Настоящая сортировка по дате и времени
    pairs.sort(key=lambda x: datetime.strptime(f"{x['date']} {x['time'].split('--')[0]}", "%d.%m.%Y %H:%M"))


    # Сохраняем результат
    with open(output_file_path, 'w', encoding='utf-8') as f:
        json.dump(pairs, f, indent=4, ensure_ascii=False)

    print(f'✅ Готово!')
    print(f'Обработано всего пар: {len(pairs)}')
    print(f'Все пары отсортированы по дате по возрастанию')
    print(f'Результат сохранён в файл {output_file_path}')


# ================= ИСПОЛЬЗОВАНИЕ =================
if __name__ == '__main__':
    sort_schedule('input.txt', 'sorted_schedule.txt')
