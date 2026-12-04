def find(tasks, id):
    for t in tasks:
        if t["id"] == id:
            return t
