{
  palekiwi.repos = {
    entries = {
      spabreaks-org = {
        path = "~/code/spabreaks/spabreaks-org";
        group = "spabreaks";
        sesh.name = "spabreaks/spabreaks-org";
        sesh.startupCommand = "_tmux_spabreaks_org";
      };
      agent-sandbox = {
        path = "~/code/spabreaks/agent-sandbox";
        group = "spabreaks";
        sesh.name = "spabreaks/agent-sandbox";
      };
      spabreaks = {
        path = "~/code/spabreaks/spabreaks";
        group = "spabreaks";
        sesh.name = "spabreaks/spabreaks";
        sesh.variants = {
          dev.startupCommand = "_tmux_spabreaks_spabreaks_dev";
          console.startupCommand = "task console";
          cypress.startupCommand = "task cypress:build-and-up";
          psql.startupCommand = "make psql";
        };
      };
      data-mcp = {
        path = "~/code/spabreaks/data-mcp";
        group = "spabreaks";
        sesh.name = "spabreaks/data-mcp";
      };
      booking-transform = {
        path = "~/code/spabreaks/booking-transform";
        sesh.variants.dev.startupCommand = "_tmux_spabreaks_booking_transform_dev";
      };
      contacts = {
        path = "~/code/spabreaks/contacts";
        sesh.name = "spabreaks/contacts";
        sesh.variants.dev.startupCommand = "_tmux_spabreaks_contacts_dev";
      };
      blog = {
        path = "~/code/spabreaks/blog";
        sesh.variants.dev.startupCommand = "_tmux_spabreaks_blog_dev";
      };
      wss = {
        path = "~/code/spabreaks/wss";
        sesh.name = "spabreaks/wss";
        sesh.variants.dev.startupCommand = "_tmux_spabreaks_wss_dev";
      };
      wss-data = {
        path = "~/code/spabreaks/wss-data";
        sesh.name = "spabreaks/wss-data";
        sesh.variants.dev.startupCommand = "_tmux_spabreaks_wss_data_dev";
      };
      my-account = {
        path = "~/code/spabreaks/my-account";
        group = "spabreaks";
        sesh.name = "spabreaks/my-account";
        sesh.variants.dev.startupCommand = "_tmux_spabreaks_my_account_dev";
      };
      voucher-portal = {
        path = "~/code/spabreaks/voucher-portal";
        group = "spabreaks";
        sesh.name = "vrs";
        sesh.variants = {
          dev.startupCommand = "_tmux_spabreaks_vrs_dev";
          psql.startupCommand = "make psql";
        };
      };

      nix-config = {
        path = "~/nix-config";
        group = "palekiwi";
      };
      config-cast = {
        path = "~/.config/cast";
        sesh.startupCommand = null;
      };
      config-cue = {
        path = "~/.config/cue";
        group = "palekiwi";
        sesh.startupCommand = null;
      };
      config-pi = {
        path = "~/.pi";
        sesh.startupCommand = null;
      };
      notes-pl.path = "~/Nextcloud-pl/Notes";
      notes-sb.path = "~/Nextcloud-sb/Notes";
      palekiwi = {
        path = "~/code/palekiwi/palekiwi";
        group = "palekiwi";
      };
      cue = {
        path = "~/code/palekiwi-labs/cue";
        group = "palekiwi";
      };
      cue-platform = {
        path = "~/code/palekiwi-labs/cue-platform";
        group = "palekiwi";
      };
      cue-plugins.path = "~/.agents/plugins/palekiwi-labs/cue-plugins";
      cue-nvim.path = "~/code/palekiwi-labs/cue.nvim";
      cast.path = "~/code/palekiwi-labs/cast";
    };

    sesh = {
      settings = {
        dir_length = 2;
        default_session.startup_command = "_tmux_git-repo";
      };
      extraSessions = [
        {
          name = "haze";
          startupCommand = "ssh haze -A";
        }
        {
          name = "kyomu";
          startupCommand = "ssh kyomu -A";
        }
        {
          name = "taskwarrior";
          startupCommand = "taskwarrior-tui";
        }
      ];
    };
  };
}
