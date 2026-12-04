public static class Finder
{
    public static dynamic Find(List<Dictionary<string, object>> tasks, object id) =>
        tasks.FirstOrDefault(t => t["id"].Equals(id));
}
