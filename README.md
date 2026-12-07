# Pantry Pages

Pantry Pages is a Rails recipe-sharing application for CSEN 278 Assignment 6, Option B.

## Features

- Browse recipes and combine filters for title, ingredient, difficulty, and maximum cooking time.
- Sign up, log in, and log out. Rails sessions persist sign-in and bcrypt hashes passwords.
- Publish, read, edit, and delete recipes with multiple measured ingredients.
- Post, read, edit, and delete comments on recipe pages.
- Save and remove favorites and view a private favorites page.
- Controllers enforce recipe and comment ownership. Invalid forms show validation errors.

## Models

| Model | Associations |
| --- | --- |
| User | Has many recipes, comments, and favorites. Has many favorite recipes through favorites. |
| Recipe | Belongs to a user. Has many comments, favorites, and recipe ingredients. Has many ingredients through recipe ingredients. |
| Ingredient | Has many recipe ingredients and recipes through them. |
| RecipeIngredient | Joins recipes and ingredients and stores quantity. |
| Comment | Belongs to a recipe and its author. |
| Favorite | Joins one user to one recipe with a database uniqueness constraint. |

## Run locally

Install Ruby 3.4.13 and Bundler. On Windows, use RubyInstaller **Ruby+Devkit 3.4.13** in a directory without spaces and complete the MSYS2 setup (`ridk install`) for native gems. From the directory containing the Gemfile, run the same commands in PowerShell or a Unix shell.

```sh
bundle install
bundle exec ruby bin/rails db:prepare
bundle exec ruby bin/rails db:seed
bundle exec ruby bin/rails server -b 127.0.0.1
```

Open [http://127.0.0.1:3000](http://127.0.0.1:3000). The local dataset includes two users, three recipes, fifteen recipe ingredient rows, three comments, and two favorites.

| Demo user | Email | Local password |
| --- | --- | --- |
| Maya | maya@example.com | PantryDemo2026! |
| Leo | leo@example.com | PantryDemo2026! |

Maya owns Lemon Garlic Pasta, while Leo owns the first comment under it. Log in as Maya to edit the recipe and save another recipe. Log in as Leo to edit his comment. Search for garlic with a 30-minute limit to find Lemon Garlic Pasta.

```sh
bundle exec ruby bin/rails test
```

## Screenshot

![Recipe browser with the sample dataset](docs/home.png)

## Push to GitHub

Create an empty repository named `recipe-sharing` on GitHub. If the downloaded folder has no Git history, run `git init -b main`, `git add .`, and `git commit -m "Build Pantry Pages recipe sharing app"` first. Replace `YOUR_GITHUB_NAME` with your username and run:

```sh
git remote add origin https://github.com/YOUR_GITHUB_NAME/recipe-sharing.git
git push -u origin main
```

If `origin` already exists, use `git remote -v` to verify its URL. For a private repository, give the instructor access and use an authenticated EC2 clone, for example via a read-only deploy key.

## Deploy to AWS EC2

1. In EC2, launch an Amazon Linux 2023 **x86_64** instance with a public IP and an SSH key pair. In its security group, allow SSH (TCP 22) from your IP and HTTP (TCP 80) from the internet so the instructor can reach it. Keep the PEM private.
2. In a Unix terminal, restrict the key with `chmod 400 recipe-key.pem`. In Windows, keep the key in a private user folder and restrict its file permissions to your account if SSH reports that the key is too open. Connect using the instance's real public IPv4 address.

   ```sh
   ssh -i recipe-key.pem ec2-user@YOUR_EC2_PUBLIC_IP
   ```

3. On EC2, install Git and Docker, then clone and build the app.

   ```sh
   sudo dnf install -y git docker
   sudo systemctl enable --now docker
   git clone https://github.com/YOUR_GITHUB_NAME/recipe-sharing.git
   cd recipe-sharing
   sudo docker build -t pantry-pages .
   ```

4. Store the app secret and the public host in an environment file outside the repo. Replace the placeholder public IP with the real value. Create a persistent volume and run the app. Container port 3000 publishes to EC2 port 80.

   ```sh
   umask 077
   printf 'SECRET_KEY_BASE=%s\nAPP_HOST=%s\n' "$(openssl rand -hex 64)" 'YOUR_EC2_PUBLIC_IP' > ~/pantry.env
   sudo docker volume create pantry-data
   sudo docker run -d --name pantry-pages --restart unless-stopped \
     --env-file "$HOME/pantry.env" -p 80:3000 \
     -v pantry-data:/app/storage pantry-pages
   ```

5. After the health endpoint responds, seed the sample dataset once. Choose a new demo password and enter it at the hidden prompt. The existing sample account passwords are preserved on subsequent seed runs.

   ```sh
   curl -f -H "Host: YOUR_EC2_PUBLIC_IP" http://localhost/up
   read -rsp 'New demo password: ' DEMO_PASSWORD
   echo
   sudo docker exec -e "DEMO_PASSWORD=$DEMO_PASSWORD" pantry-pages bundle exec ruby bin/rails db:seed
   unset DEMO_PASSWORD
   ```

6. From outside EC2, open `http://YOUR_EC2_PUBLIC_IP/` and `http://YOUR_EC2_PUBLIC_IP/up`. If a check fails, inspect `sudo docker logs pantry-pages`. Submit the real GitHub repository URL and the working EC2 URL, and keep EC2 reachable during grading.

This HTTP configuration is for the course demo. Use throwaway credentials there. For an HTTPS deployment, put a TLS-terminating proxy or load balancer in front, set `HTTPS_ONLY=1` and set `APP_HOST` to the public hostname. SQLite lives in the named Docker volume on one instance.

## Known limitations

The application uses SQLite for a single-instance deployment. It has no email verification, password recovery, uploads, or admin role. Demo users have the same permissions as any registered user. Adding more than the initial ingredient row in a recipe form requires JavaScript.
