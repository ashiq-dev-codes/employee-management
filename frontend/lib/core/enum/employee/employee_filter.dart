/// The filter chips above the employee list; [apiValue] is the API's `filter`.
enum EmployeeFilter {
  all('All', 'all'),
  longService('Long service', 'long_service'),
  active('Active', 'active'),
  inactive('Inactive', 'inactive');

  const EmployeeFilter(this.label, this.apiValue);

  final String label;
  final String apiValue;
}
