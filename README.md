# DIY Recipe

DIY Recipe is a Ruby on Rails app for sharing recipes, discovering dishes by ingredient, and saving favorites. It was built for CSEN 278 Assignment 6, Option B.

![DIY Recipe home page with sample recipes](docs/home.png)

## 1. Choose a setup method

The most consistent setup on **macOS (Intel or Apple Silicon), Windows, and Linux** is Docker. Install [Docker Desktop](https://www.docker.com/products/docker-desktop/), open a terminal in this project directory, and run:

```sh
docker compose up --build
```

When Rails starts, open [http://127.0.0.1:3000](http://127.0.0.1:3000). The first build downloads the Ruby image and project gems. Recipe data is kept in the `recipe_storage` Docker volume, so it survives container restarts. Stop the app with **Ctrl+C**; start it again with `docker compose up`. No host Ruby, Rails, SQLite, Xcode tools, MSYS2, or database server is needed for this method.

To remove the containers while keeping recipe data, run `docker compose down`. Only use `docker compose down -v` when you intentionally want to delete the local recipe database and start over.

To run without Docker, install **Ruby 3.2.2** as described below. Rails 8.1 supports Ruby 3.2 or newer, and the Gemfile accepts supported Ruby versions from 3.2 through 4.0. The `.ruby-version` file selects 3.2.2 as a broadly available baseline. You also need Bundler, a terminal, a modern web browser, and internet access for the first installation. Rails and SQLite are installed by Bundler; there is no database service to configure.

### Windows PowerShell

1. Download and run **Ruby+Devkit 3.2.2** from the [RubyInstaller archives](https://rubyinstaller.org/downloads/archives/). Choose the installer for your machine's architecture. Install to a path without spaces, such as `C:\Ruby32-x64`, and enable the option to add Ruby to PATH.
2. Complete the MSYS2 and development toolchain setup at the end of the installer. If you skipped it, open a fresh PowerShell, run `ridk install`, and follow the prompts to install MSYS2 and the development toolchain.
3. Restart VS Code or open a new terminal so it picks up the updated PATH. If you use Ubuntu through WSL, follow the Ubuntu instructions inside the WSL terminal instead.

### macOS

Run `xcode-select --install` if the Command Line Tools are missing. With [Homebrew](https://brew.sh/) installed, run the following in Terminal. These shell commands assume macOS's default zsh.

```sh
brew install rbenv ruby-build openssl@3 libyaml readline sqlite pkgconf
eval "$(rbenv init - zsh)"
rbenv install -s 3.2.2
```

To configure rbenv for new terminals, run `rbenv init` and follow its shell setup instructions.

### Ubuntu / Debian Linux (including Ubuntu on WSL)

Install build dependencies and set up [rbenv](https://github.com/rbenv/rbenv#installation) with [ruby-build](https://github.com/rbenv/ruby-build#readme). The example uses Bash.

```sh
sudo apt update
sudo apt install -y build-essential git curl libssl-dev libreadline-dev zlib1g-dev libyaml-dev libffi-dev libgmp-dev libsqlite3-dev pkg-config
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build
export PATH="$HOME/.rbenv/bin:$PATH"
eval "$(rbenv init - bash)"
rbenv install -s 3.2.2
```

If rbenv or ruby-build is already installed, use the existing installation and skip its clone command. For other Linux distributions, install the corresponding build packages from the [ruby-build setup guide](https://github.com/rbenv/ruby-build/wiki#suggested-build-environment), then use rbenv to install the same Ruby version.

## 2. Open the project and install gems

Unzip the project if you received it as an archive. In VS Code, choose **File → Open Folder** and open the directory containing `Gemfile`, `app`, and `db`. Choose **Terminal → New Terminal**. You can also use a standalone terminal and run `cd` with the path to that directory.

Run the following commands in the project directory on any of the platforms above.

```sh
ruby -v
bundle -v
bundle install
```

Confirm that `ruby -v` shows Ruby 3.2.2 (or another version accepted by the Gemfile). If you use rbenv, it reads the project's `.ruby-version` once you enter the project folder. If `bundle` is missing, run `gem install bundler` and retry. The lockfile includes Windows, Intel/Apple Silicon macOS, and Intel/ARM Linux platforms. If Bundler still reports that your platform is missing, run `ruby -e 'puts Gem::Platform.local'`, then run `bundle lock --add-platform YOUR_PLATFORM` using the printed value and retry `bundle install`.

## 3. Prepare the database and start Rails

From the same directory, run these commands one at a time.

```sh
bundle exec ruby bin/rails db:prepare
bundle exec ruby bin/rails db:seed
bundle exec ruby bin/rails server -b 127.0.0.1 -p 3000
```

When Puma reports that it is listening, open [http://127.0.0.1:3000](http://127.0.0.1:3000). Leave the terminal open while you use the site. Press **Ctrl+C** in that terminal to stop it. On subsequent runs, start with the server command. Run `db:prepare` again after pulling a change that adds migrations. Your local recipes, accounts, comments and favorites are stored in `storage/development.sqlite3`.

## 4. Try the app

You can browse without an account. The seed data includes two users, three recipes, fifteen measured ingredient entries, three comments and two favorites.

| Demo user | Email | Local password |
| --- | --- | --- |
| Maya | `maya@example.com` | `TestUser-123` |
| Leo | `leo@example.com` | `TestUser-123` |

If you already ran the app with an earlier version of these demo accounts, run `bundle exec ruby bin/rails db:seed` again to update their passwords. Existing recipes, comments, and favorites are preserved.

1. **Browse and filter.** On the home page, enter `garlic` as the ingredient and `30` as the maximum minutes, then click **Search**. Open **Lemon Garlic Pasta** to see its quantities, instructions, and comments.
2. **Create or edit a recipe.** Log in as Maya, then use **Share a recipe**. Enter a title, description, difficulty, total minutes, at least one ingredient with its quantity, and cooking instructions. Use **Add ingredient** to add rows. Publish the recipe, then use **Edit recipe** or **Delete recipe** on its detail page. Maya can also edit the sample pasta recipe.
3. **Try comments and permissions.** Log out and log in as Leo. Open the pasta recipe, post a comment, then edit or delete your own comment. Leo can edit his sample comment on the page. The recipe itself belongs to Maya.
4. **Save a favorite.** On a recipe page, click **Save to favorites** and open **Favorites** in the navigation bar. Use **Remove favorite** on the recipe page to remove it from your list.
5. **Create your own account.** Use **Log out**, then **Sign up**. Enter a name, a valid email address, and a password of at least eight characters. Use this account to try the same workflow with your own content.

## Troubleshooting

| Symptom | What to do |
| --- | --- |
| Ruby or Bundler is missing in VS Code | Close and reopen VS Code after installing Ruby. Check `ruby -v` and `bundle -v` again from the project directory. |
| Bundler cannot find the Gemfile | Change to the directory containing `Gemfile` and rerun the command. |
| A native gem fails to build | Complete the MSYS2 toolchain setup on Windows or install the build packages for your macOS/Linux environment, then retry `bundle install`. |
| Rails reports pending migrations or a missing database | Run `bundle exec ruby bin/rails db:prepare`, then restart Rails. |
| The home page has no sample recipes | Run `bundle exec ruby bin/rails db:seed` and refresh the page. |
| Port 3000 is already in use | Stop your existing Rails server or start a second instance on port 3001 with `bundle exec ruby bin/rails server -b 127.0.0.1 -p 3001 -P tmp/pids/rails-3001.pid`. Open `http://127.0.0.1:3001`. |

## Tests

Run the Rails integration tests from the project directory. They use a separate test database and cover account sessions, recipe and comment CRUD, ownership checks, filtering, and favorites.

```sh
bundle exec ruby bin/rails test
```

## Models and associations

| Model | Associations |
| --- | --- |
| User | Has many recipes, comments, and favorites. Has many favorite recipes through favorites. |
| Recipe | Belongs to a user. Has many comments, favorites, and recipe ingredients. Has many ingredients through recipe ingredients. |
| Ingredient | Has many recipe ingredients and recipes through them. |
| RecipeIngredient | Belongs to a recipe and an ingredient. Stores the amount used in that recipe. |
| Comment | Belongs to a recipe and its author. |
| Favorite | Links one user to one recipe. The database prevents duplicate favorites for a user and recipe. |

## Known limitations

The app uses SQLite, and it has no email verification, password recovery, image uploads, or admin role. Demo users have the same permissions as other registered users. JavaScript is needed to add extra ingredient rows in the recipe editor.
