from dataclasses import dataclass


@dataclass
class Task:
    id: int
    name: str
    done: bool


def find_task_by_id(tasks: list[Task], task_id: int) -> Task | None:
    return next((task for task in tasks if task.id == task_id), None)
