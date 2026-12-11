/// The orders the employee list can be sorted in; [apiValue] is the API's `sort`.
enum EmployeeSort {
  name('Name A–Z', 'name'),
  longestService('Longest service', 'longest_service'),
  newest('Newest first', 'newest');

  const EmployeeSort(this.label, this.apiValue);

  final String label;
  final String apiValue;
}
