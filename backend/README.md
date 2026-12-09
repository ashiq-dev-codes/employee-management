# Employee Management — API

Laravel 13, API only. Lists employees with `years_of_service` and `is_highlighted` (active and more than 5 years of service).

```bash
composer setup     # install, .env, app key, SQLite file, migrate + seed
composer dev       # http://127.0.0.1:8000/api/employees
php artisan test   # every case of the rule, the JSON shape and the 404s
```

- How to run everything, the API and the decisions: [../README.md](../README.md)
- Structure and conventions: [AGENTS.md](AGENTS.md)
- The contract: [../docs/spec.md](../docs/spec.md)
