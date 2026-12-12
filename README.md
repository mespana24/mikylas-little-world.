# Mikyla's Little World ♡ setup
1. Create a free project at supabase.com.
2. SQL Editor: paste all of setup.sql and Run.
3. Authentication > Users > Add user (your email, a strong password, auto-confirm).
4. Authentication > Sign In / Providers: turn OFF "Allow new users to sign up".
5. SQL Editor: run  insert into public.admins select id from auth.users where email = 'YOUR_EMAIL';
6. Put your Project URL and anon key into config.js.
7. Go to app.netlify.com/drop and drag this whole folder in. Claim the site and rename it.
8. Your public link is the site address; your dashboard is that address + /admin.

Test: upload a photo unpublished, open the site in a private window (it must not appear), then publish it.
