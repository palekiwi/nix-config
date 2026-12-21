{
  palekiwi.repos = {
    entries = {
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
        sesh.name = "spabreaks/booking-transform";
        path = "~/code/spabreaks/booking-transform";
        sesh.variants.dev.startupCommand = "_tmux_spabreaks_booking_transform_dev";
      };
      contacts = {
        path = "~/code/spabreaks/contacts";
        sesh.name = "spabreaks/contacts";
        sesh.variants.dev.startupCommand = "_tmux_spabreaks_contacts_dev";
      };
      blog = {
        sesh.name = "spabreaks/blog";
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
        sesh.name = "spabreaks/voucher-portal";
        sesh.variants = {
          dev.startupCommand = "_tmux_spabreaks_vrs_dev";
          psql.startupCommand = "make psql";
        };
      };

      customer-portal = {
        path = "~/code/spabreaks/customer-portal";
        sesh.name = "spabreaks/customer-portal";
      };
      esign-api = {
        path = "~/code/spabreaks/esign-api";
        sesh.name = "spabreaks/esign-api";
      };
      finance-tools = {
        path = "~/code/spabreaks/finance-tools";
        sesh.name = "spabreaks/finance-tools";
      };
      esign-frontend = {
        path = "~/code/spabreaks/esign-frontend";
        sesh.name = "spabreaks/esign-frontend";
      };
      reviews = {
        path = "~/code/spabreaks/reviews";
        sesh.name = "spabreaks/reviews";
      };
      apache-airflow = {
        path = "~/code/spabreaks/apache-airflow";
        sesh.name = "spabreaks/apache-airflow";
      };
      bq-views = {
        path = "~/code/spabreaks/bq-views";
        sesh.name = "spabreaks/bq-views";
      };
      sb-scripts = {
        path = "~/code/spabreaks/sb-scripts";
        sesh.name = "spabreaks/sb-scripts";
      };
      terraform = {
        path = "~/code/spabreaks/terraform";
        group = "spabreaks";
        sesh.name = "spabreaks/terraform";
      };
      casm-home = {
        path = "~/code/palekiwi/casm-home";
        sesh.name = "palekiwi/casm-home";
        group = "palekiwi";
      };
      data-agents = {
        path = "~/code/palekiwi/data-agents";
        sesh.name = "palekiwi/data-agents";
      };

      nix-config = {
        sesh.name = "palekiwi/nix-config";
        path = "~/nix-config";
        group = "palekiwi";
      };
      config-cue = {
        path = "~/.config/cue";
        group = "palekiwi";
      };
      config-pi.path = "~/.pi";
      notes-pl.path = "~/Nextcloud-pl/Notes";
      notes-sb.path = "~/Nextcloud-sb/Notes";
      cue = {
        sesh.name = "palekiwi-labs/cue";
        path = "~/code/palekiwi-labs/cue";
        group = "palekiwi";
      };
      cue-platform = {
        sesh.name = "palekiwi-labs/cue-platform";
        path = "~/code/palekiwi-labs/cue-platform";
        group = "palekiwi";
      };
      cue-plugins.path = "~/.agents/plugins/palekiwi-labs/cue-plugins";
      cue-nvim = {
        path = "~/code/palekiwi-labs/cue.nvim";
        sesh.name = "palekiwi-labs/cue.nvim";
      };
    };

    sesh = {
      settings.dir_length = 2;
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
