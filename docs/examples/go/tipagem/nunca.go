package tipagem

func Find(tasks []map[string]any, id any) map[string]any {
	for _, t := range tasks {
		if t["id"] == id {
			return t
		}
	}
	return nil
}
