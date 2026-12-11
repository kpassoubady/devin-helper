classify_file() {
	local rel_path="$1"
	local dir_path
	dir_path="$(dirname "$rel_path")"

	if [[ "$dir_path" == *context* ]]; then
		echo 'context'; return
	fi
	if [[ "$dir_path" == 'rules' ]] || [[ "$dir_path" == */rules* ]]; then
		echo 'rules'; return
	fi
	echo 'skip'
}

sync_skills() {
	local target_dir="$1"
	local skills_dir="$target_dir/skills"
	local source_dir="$HUB_DIR/devin/skills"

	[ -d "$source_dir" ] || return 0
	mkdir -p "$skills_dir"

	for skill_src in "$source_dir"/*/; do
		[ -d "$skill_src" ] || continue
		local skill_name
		skill_name="$(basename "$skill_src")"
		local target_skill="$skills_dir/$skill_name"

		if [ -e "$target_skill" ] && [ ! -L "$target_skill" ]; then
			echo "  SKIP (local)  skills/$skill_name"
			SKIPPED=$((SKIPPED + 1))
			continue
		fi

		if [ -L "$target_skill" ]; then
			local existing_target
			existing_target="$(readlink "$target_skill")"
			local expected_target
			expected_target="$(make_relative_path "$skills_dir" "$skill_src")"
			if [ "$existing_target" = "$expected_target" ]; then
				UNCHANGED=$((UNCHANGED + 1))
				continue
			fi
			rm "$target_skill"
		fi

		local rel_link
		rel_link="$(make_relative_path "$skills_dir" "$skill_src")"
		ln -s "$rel_link" "$target_skill"
		echo "  CREATED       skills/$skill_name → $rel_link"
		CREATED=$((CREATED + 1))
	done
}

make_relative_path() {
	python3 -c "import os.path; print(os.path.relpath('$2', '$1'))"
}

sync_devin() {
	local target_dir="$1"

	mkdir -p "$target_dir/rules" "$target_dir/context"

	echo "[devin] Syncing → $target_dir"
	echo ''

	sync_skills "$target_dir"

	while IFS= read -r -d '' file; do
		local rel_path="${file#$HUB_DIR/}"
		local filename
		filename="$(basename "$rel_path")"
		local category
		category="$(classify_file "$rel_path")"

		[ "$category" = 'skip' ] && continue

		local target_subdir="$target_dir/$category"
		local target_file="$target_subdir/$filename"

		if [ -e "$target_file" ] && [ ! -L "$target_file" ]; then
			echo "  SKIP (local)  $category/$filename"
			SKIPPED=$((SKIPPED + 1))
			continue
		fi

		if [ -L "$target_file" ]; then
			local existing_target
			existing_target="$(readlink "$target_file")"
			local expected_target
			expected_target="$(make_relative_path "$target_subdir" "$file")"
			if [ "$existing_target" = "$expected_target" ]; then
				UNCHANGED=$((UNCHANGED + 1))
				continue
			fi
			rm "$target_file"
		fi

		if [ -L "$target_file" ]; then
			echo "  CONFLICT      $category/$filename"
			SKIPPED=$((SKIPPED + 1))
			continue
		fi

		local rel_link
		rel_link="$(make_relative_path "$target_subdir" "$file")"
		ln -s "$rel_link" "$target_file"
		echo "  CREATED       $category/$filename → $rel_link"
		CREATED=$((CREATED + 1))

	done < <(find "$HUB_DIR/rules" "$HUB_DIR/devin/context" -name '*.md' -type f -print0 2>/dev/null)

	for subdir in skills rules context workflows; do
		local target_subdir="$target_dir/$subdir"
		[ -d "$target_subdir" ] || continue
		for link in "$target_subdir"/*; do
			[ -e "$link" ] || [ -L "$link" ] || continue
			if [ -L "$link" ] && [ ! -e "$link" ]; then
				local fname
				fname="$(basename "$link")"
				echo "  REMOVED       $subdir/$fname (stale symlink)"
				rm "$link"
				STALE=$((STALE + 1))
			fi
		done
	done

}
