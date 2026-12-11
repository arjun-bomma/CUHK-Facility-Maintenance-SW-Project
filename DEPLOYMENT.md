# Release checks

1. Review Git status including the new migration. Keep the repository private if previous revisions contain personal identifiers. Confirm TA access. Never commit real credentials.
2. After approval, push the reviewed revision. Inspect GitHub Actions for both suites and the coverage artifact. Verify the run head SHA.
3. After approval, connect the repository as a Render Blueprint. The Dockerfile installs from the frozen lockfile, prepares SQLite and starts Puma on PORT. Render generates SECRET_KEY_BASE. Keep it private and stable. Use one instance behind HTTPS. For durable storage use a plan supporting a persistent volume at /app/storage. Ephemeral storage may lose all edits on restart.
4. Check /up, /login and /stylesheets/application.css over HTTPS. Test all three demo logins and follow VIDEO_SCRIPT.md. Check the saved request after restart before claiming persistence.
5. Add the verified live URL and CI evidence to README. A documentation commit changes the SHA. Recheck the final run and provide its exact permalink alongside the submitted SHA. Keep links and the graded version available through grading.
6. Record the submitted version and verify video access in a signed-out window. Submit the repository URL, full SHA and video through the course channel.
