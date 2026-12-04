public record TaskDto(int Id, string Name, bool Done);

public static class TaskFinder
{
    public static TaskDto? FindTaskById(IEnumerable<TaskDto> tasks, int taskId) =>
        tasks.FirstOrDefault(task => task.Id == taskId);
}
