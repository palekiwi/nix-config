{
  palekiwi.repos = {
    entries = {
      spabreaks = {
        agent-sandbox.path = "~/code/spabreaks/agent-sandbox";
        agent-sandbox-home.path = "~/code/spabreaks/agent-sandbox-home";
        spabreaks = {
          path = "~/code/spabreaks/spabreaks";
          sesh.variants = {
            dev.startupCommand = "_tmux_spabreaks_spabreaks_dev";
            console.startupCommand = "task console";
            cypress.startupCommand = "task cypress:build-and-up";
            psql.startupCommand = "make psql";
          };
        };
        data-mcp.path = "~/code/spabreaks/data-mcp";
        booking-transform = {
          path = "~/code/spabreaks/booking-transform";
          sesh.variants.dev.startupCommand = "_tmux_spabreaks_booking_transform_dev";
        };
        contacts = {
          path = "~/code/spabreaks/contacts";
          sesh.variants.dev.startupCommand = "_tmux_spabreaks_contacts_dev";
        };
        blog = {
          path = "~/code/spabreaks/blog";
          sesh.variants.dev.startupCommand = "_tmux_spabreaks_blog_dev";
        };
        wss = {
          path = "~/code/spabreaks/wss";
          sesh.variants.dev.startupCommand = "_tmux_spabreaks_wss_dev";
        };
        wss-data = {
          path = "~/code/spabreaks/wss-data";
          sesh.variants.dev.startupCommand = "_tmux_spabreaks_wss_data_dev";
        };
        my-account = {
          path = "~/code/spabreaks/my-account";
          sesh.variants.dev.startupCommand = "_tmux_spabreaks_my_account_dev";
        };
        voucher-portal = {
          path = "~/code/spabreaks/voucher-portal";
          sesh.variants = {
            dev.startupCommand = "_tmux_spabreaks_vrs_dev";
            psql.startupCommand = "make psql";
          };
        };
        customer-portal.path = "~/code/spabreaks/customer-portal";
        esign-api.path = "~/code/spabreaks/esign-api";
        finance-tools.path = "~/code/spabreaks/finance-tools";
        esign-frontend.path = "~/code/spabreaks/esign-frontend";
        reviews.path = "~/code/spabreaks/reviews";
        apache-airflow.path = "~/code/spabreaks/apache-airflow";
        bq-views.path = "~/code/spabreaks/bq-views";
        sb-scripts.path = "~/code/spabreaks/sb-scripts";
        terraform.path = "~/code/spabreaks/terraform";
        ai-assets.path = "~/code/spabreaks/ai-assets";
        ai-gateway.path = "~/code/spabreaks/ai-gateway";
      };

      palekiwi = {
        casm-home.path = "~/code/palekiwi/casm-home";
        data-agents.path = "~/code/palekiwi/data-agents";
        nix-config.path = "~/code/palekiwi/nix-config";
        cue = {
          path = "~/code/palekiwi-labs/cue";
          sesh.name = "palekiwi-labs/cue";
        };
        cue-platform = {
          path = "~/code/palekiwi-labs/cue-platform";
          sesh.name = "palekiwi-labs/cue-platform";
        };
        cue-nvim = {
          path = "~/code/palekiwi-labs/cue.nvim";
          sesh.name = "palekiwi-labs/cue.nvim";
        };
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
