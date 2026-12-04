package tipagem

type Task struct {
	ID   int
	Name string
	Done bool
}

func FindTaskByID(tasks []Task, taskID int) (Task, bool) {
	for _, task := range tasks {
		if task.ID == taskID {
			return task, true
		}
	}
	return Task{}, false
}
